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
      bytes: Uint8List.fromList(response.data.codeUnits),
    );
  }

  @override
  Future<Response> sendRequest(Request request) async {
    final stopWatch = Stopwatch();

    stopWatch.start();

    final response = await dio.request(
      request.url,
      queryParameters: request.queryParams,
      data: request.body?.content,
      options: Options(
        method: request.method,
        sendTimeout: request.settings.timeout,
        receiveTimeout: request.settings.timeout,
        headers: Map.from(request.headers)..removeWhere((key, _) => key.isEmpty),
        followRedirects: request.settings.followRedirects,
        maxRedirects: request.settings.maxRedirects,
      ),
    );

    final contentTypeHeader = response.headers['content-type']?.first.split(';').first;
    final contentType = switch (contentTypeHeader) {
      'text/html' => ContentType.html,
      'application/json' => ContentType.json,
      _ => ContentType.unknown,
    };

    stopWatch.stop();

    final elapsedSeconds = stopWatch.elapsedMilliseconds / 1000;

    final data = response.toString();

    return Response(
      data: data,
      size: data.length,
      contentType: contentType,
      headers: Map.from(response.headers.map),
      statusCode: response.statusCode!,
      time: elapsedSeconds,
    );
  }

  @override
  Future<void> deleteRequest(String id) async => dataSource.delete(id);

  @override
  Future<void> saveRequest(Request request) => dataSource.save(request);
}
