import 'dart:convert';
import 'dart:typed_data';

import 'package:yetti_client/domain/enums/content_type.dart';

class Response {
  final String data;
  final Uint8List? bytes;
  final ContentType contentType;
  final int size;
  final Map<String, List<String>> headers;
  final int statusCode;
  final double time;

  const Response({
    required this.data,
    required this.size,
    required this.contentType,
    required this.headers,
    required this.statusCode,
    required this.time,
    this.bytes,
  });

  Uint8List get bodyBytes => bytes ?? Uint8List.fromList(utf8.encode(data));

  String get fileName => 'response.${contentType.fileExtension}';
}
