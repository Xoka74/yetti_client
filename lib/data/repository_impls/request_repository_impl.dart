import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:yetti_client/data/data_sources/request_data_source.dart';
import 'package:yetti_client/domain/enums/content_type.dart';
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/response.dart';
import 'package:yetti_client/domain/repositories/request_repository.dart';
import 'package:dio/dio.dart' hide Response;
import 'package:injectable/injectable.dart';

@Injectable(as: RequestRepository)
class RequestRepositoryImpl implements RequestRepository {
  final Dio dio;
  final RequestDataSource dataSource;
  final FilePicker filePicker;

  RequestRepositoryImpl(
    this.dio,
    this.dataSource,
    this.filePicker,
  );

  @override
  Stream<List<Request>> get requests => dataSource.requests;

  @override
  Stream<List<Request>> requestsByCollection(String collectionId) => dataSource.requestsByCollection(collectionId);

  @override
  Stream<Request?> requestStream(String id) => dataSource.request(id);

  @override
  Future<Request?> getRequest(String id) => dataSource.getRequest(id);

  @override
  Future<void> saveResponse(Response response) async {
    await filePicker.saveFile(
      fileName: response.fileName,
      allowedExtensions: [],
      bytes: response.bodyBytes,
    );
  }

  @override
  Future<Response> sendRequest(Request request, {RequestCancellation? cancellation}) async {
    final stopWatch = Stopwatch();

    final token = CancelToken();
    cancellation?.attach(token.cancel);

    stopWatch.start();

    final response = await dio.request<Uint8List>(
      request.url,
      queryParameters: request.queryParams,
      data: request.body?.content,
      cancelToken: token,
      options: Options(
        method: request.method,
        responseType: ResponseType.bytes,
        validateStatus: (status) => status != null,
        sendTimeout: request.settings.timeout,
        receiveTimeout: request.settings.timeout,
        headers: Map.from(request.headers)..removeWhere((key, _) => key.isEmpty),
        followRedirects: request.settings.followRedirects,
        maxRedirects: request.settings.maxRedirects,
      ),
    );

    final payload = response.data;
    final bytes = payload is Uint8List ? payload : Uint8List.fromList(payload ?? const <int>[]);

    final contentTypeHeader = response.headers['content-type']?.first;
    final classified = _classifyResponse(contentTypeHeader, bytes);

    stopWatch.stop();

    final elapsedSeconds = stopWatch.elapsedMilliseconds / 1000;

    return Response(
      data: classified.data,
      bytes: bytes,
      size: bytes.length,
      contentType: classified.contentType,
      headers: Map.from(response.headers.map),
      statusCode: response.statusCode!,
      time: elapsedSeconds,
    );
  }

  ({ContentType contentType, String data}) _classifyResponse(String? contentTypeHeader, Uint8List bytes) {
    final mime = contentTypeHeader?.split(';').first.trim().toLowerCase();
    return switch (mime) {
      'text/html' => (contentType: ContentType.html, data: _decodeText(bytes)),
      'application/json' => (contentType: ContentType.json, data: _decodeText(bytes)),
      String mime when mime.startsWith('text/') => (contentType: ContentType.text, data: _decodeText(bytes)),
      String mime when _isBinaryMime(mime) => (contentType: ContentType.binary, data: ''),
      _ => _sniffBytes(bytes),
    };
  }

  bool _isBinaryMime(String mime) =>
      mime == 'application/octet-stream' ||
      mime.startsWith('image/') ||
      mime.startsWith('video/') ||
      mime.startsWith('audio/') ||
      mime.startsWith('font/') ||
      mime == 'application/pdf' ||
      mime == 'application/zip' ||
      mime == 'application/gzip' ||
      mime == 'application/x-tar' ||
      mime == 'application/x-7z-compressed' ||
      mime == 'application/x-bzip2' ||
      mime == 'application/javascript-wasm' ||
      mime == 'application/wasm' ||
      mime.endsWith('+zip') ||
      mime.endsWith('+binary');

  ({ContentType contentType, String data}) _sniffBytes(Uint8List bytes) {
    if (bytes.isEmpty) return (contentType: ContentType.unknown, data: '');
    try {
      return (contentType: ContentType.text, data: utf8.decode(bytes));
    } on FormatException {
      return (contentType: ContentType.binary, data: '');
    }
  }

  String _decodeText(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes);
    }
  }

  @override
  Future<void> deleteRequest(String id) async => dataSource.delete(id);

  @override
  Future<void> saveRequest(Request request) => dataSource.save(request);
}
