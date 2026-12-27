import 'package:yetti_client/domain/models/request_body.dart';
import 'package:yetti_client/domain/models/request_settings.dart';

class Request {
  final String id;
  final String name;
  final String url;
  final String collectionId;
  final String method;
  final RequestBody? body;
  final Map<String, String> queryParams;
  final Map<String, String> headers;
  final RequestSettings settings;

  const Request({
    required this.id,
    required this.name,
    required this.url,
    required this.collectionId,
    required this.method,
    required this.body,
    required this.queryParams,
    required this.headers,
    required this.settings,
  });

  Request copyWith({
    String? id,
    String? name,
    String? url,
    String? collectionId,
    String? method,
    RequestBody? body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    RequestSettings? settings,
  }) => Request(
    id: id ?? this.id,
    name: name ?? this.name,
    url: url ?? this.url,
    collectionId: collectionId ?? this.collectionId,
    method: method ?? this.method,
    body: body ?? this.body,
    queryParams: queryParams ?? this.queryParams,
    headers: headers ?? this.headers,
    settings: settings ?? this.settings,
  );
}
