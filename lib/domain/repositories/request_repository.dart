import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/response.dart';

abstract class RequestRepository {
  Future<Response> sendRequest(Request request);

  Future<void> saveResponse(Response response);

  Future<void> saveRequest(Request request);

  Stream<List<Request>> get requests;

  Stream<List<Request>> requestsByCollection(String collectionId);

  Future<Request?> getRequest(String id);

  Stream<Request?> requestStream(String id);

  Future<void> deleteRequest(String id);
}
