import 'dart:async';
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
}
