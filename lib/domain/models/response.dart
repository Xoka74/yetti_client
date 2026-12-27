import 'package:yetti_client/domain/enums/content_type.dart';

class Response {
  final String data;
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
  });

  String get fileName => 'response.${contentType.fileExtension}';
}
