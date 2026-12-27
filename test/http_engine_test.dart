import 'dart:async';
import 'dart:typed_data';
import 'package:yetti_client/domain/enums/content_type.dart' as domain;
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/request_settings.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_cubit.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yetti_client/data/data_sources/request_data_source.dart';
import 'package:yetti_client/data/repository_impls/request_repository_impl.dart';

class _Source implements RequestDataSource {
  @override
  Future<Request?> getRequest(String id) async => Request(
    id: id,
    name: 'test',
    url: '',
    collectionId: '1',
    method: 'GET',
    body: null,
    headers: const {},
    queryParams: const {},
    settings: const RequestSettings(),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePicker {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingPicker extends FilePicker {
  final saved = <({String? fileName, List<String>? allowedExtensions, Uint8List? bytes})>[];

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saved.add((fileName: fileName, allowedExtensions: allowedExtensions, bytes: bytes));
    return fileName;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('cancel stops a pending request and keeps edits', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final received = Completer<void>();
    server.listen((request) => received.complete());
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    final cubit = RequestCubit(RequestRepositoryImpl(dio, _Source(), _Picker()), '1');
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((state) => state is RequestIdleState);
    await cubit.onUrlChanged('http://127.0.0.1:${server.port}/slow');
    final pending = cubit.sendRequest();
    await received.future.timeout(const Duration(seconds: 5));
    await cubit.sendRequest().timeout(const Duration(seconds: 2));
    await cubit.onUrlChanged('https://example.com/next');
    cubit.cancelRequest();
    await pending.timeout(const Duration(seconds: 3));
    expect((cubit.state as RequestIdleState).request.url, 'https://example.com/next');
  });

  test('preserves error responses, UTF-8 and binary payloads', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    final source = _Source();
    final repository = RequestRepositoryImpl(dio, source, _Picker());
    final sample = (await source.getRequest('1'))!;
    const json = '{ "message": "Привет 🌍" }';
    final bytes = [0, 255, 254, 128, 13, 10];
    server.listen((request) async {
      final code = int.parse(request.uri.pathSegments.single);
      final response = request.response..statusCode = code;
      response.headers.contentType = code == 200 ? ContentType.binary : ContentType.json;
      response.add(code == 200 ? bytes : utf8.encode(json));
      await response.close();
    });
    for (final code in [422, 500, 200]) {
      final result = await repository.sendRequest(sample.copyWith(url: 'http://127.0.0.1:${server.port}/$code'));
      expect(result.statusCode, code);
      expect(result.size, code == 200 ? bytes.length : utf8.encode(json).length);
      expect(result.bytes, code == 200 ? bytes : utf8.encode(json));
      if (code != 200) expect(result.data, json);
    }
  });

  test('binary payloads stay binary, text/plain stays readable, save writes exact bytes', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    final repository = RequestRepositoryImpl(dio, _Source(), _RecordingPicker());
    final sample = (await _Source().getRequest('1'))!;
    const text = 'héllo 🌍 plain text';
    final binary = Uint8List.fromList([0, 1, 255, 254, 13, 10, 0]);
    server.listen((request) async {
      switch (request.uri.pathSegments.single) {
        case 'binary':
          request.response.headers.set('content-type', 'application/octet-stream');
          request.response.add(binary);
        case 'image':
          request.response.headers.set('content-type', 'image/png');
          request.response.add(binary);
        case 'text':
          request.response.headers.set('content-type', 'text/plain; charset=utf-8');
          request.response.add(utf8.encode(text));
      }
      await request.response.close();
    });

    final binaryResult = await repository.sendRequest(sample.copyWith(url: 'http://127.0.0.1:${server.port}/binary'));
    expect(binaryResult.contentType, domain.ContentType.binary);
    expect(binaryResult.bytes, binary);
    expect(binaryResult.data, isEmpty);
    expect(binaryResult.size, binary.length);
    expect(binaryResult.fileName, 'response.bin');

    final imageResult = await repository.sendRequest(sample.copyWith(url: 'http://127.0.0.1:${server.port}/image'));
    expect(imageResult.contentType, domain.ContentType.binary);
    expect(imageResult.bytes, binary);

    final textResult = await repository.sendRequest(sample.copyWith(url: 'http://127.0.0.1:${server.port}/text'));
    expect(textResult.contentType, domain.ContentType.text);
    expect(textResult.data, text);
    expect(textResult.bytes, utf8.encode(text));

    final picker = repository.filePicker as _RecordingPicker;
    await repository.saveResponse(binaryResult);
    expect(picker.saved, hasLength(1));
    expect(picker.saved.single.fileName, 'response.bin');
    expect(picker.saved.single.bytes, binary);
  });
}
