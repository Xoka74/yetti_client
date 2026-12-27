import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/response.dart';

class RequestSnapshot {
  final Request request;
  final Response response;

  RequestSnapshot({required this.request, required this.response});
}
