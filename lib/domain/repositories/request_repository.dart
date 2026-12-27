import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/response.dart';

abstract class RequestRepository {
  Future<Response> sendRequest(Request request, {RequestCancellation? cancellation});

  Future<void> saveResponse(Response response);

  Future<void> saveRequest(Request request);

  Stream<List<Request>> get requests;

  Stream<List<Request>> requestsByCollection(String collectionId);

  Future<Request?> getRequest(String id);

  Stream<Request?> requestStream(String id);

  Future<void> deleteRequest(String id);
}

class RequestCancellation {
  void Function()? _cancel;
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void attach(void Function() callback) {
    if (_cancelled) {
      callback();
    } else {
      _cancel = callback;
    }
  }

  void cancel() {
    _cancelled = true;
    _cancel?.call();
    _cancel = null;
  }
}
