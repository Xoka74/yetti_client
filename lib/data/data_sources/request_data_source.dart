import 'package:yetti_client/domain/models/request.dart';
import 'package:injectable/injectable.dart';
import 'package:yetti_client/domain/models/request_settings.dart';

@singleton
class RequestDataSource {
  final List<Request> _requests = [
    const Request(
      id: '1',
      name: 'sample',
      url: 'https://google.com',
      // url: 'https://jsonplaceholder.typicode.com/todos/1',
      collectionId: '1',
      method: 'GET',
      body: null,
      queryParams: {},
      // headers: {'Sample': 'test', 'Some other': 'test123'},
      headers: {},
      settings: RequestSettings(),
    ),
  ];

  Stream<List<Request>> get requests {
    // return box.watch().map((_) => box.values.toList()).startWith(box.values.toList());
    throw UnimplementedError();
  }

  Stream<List<Request>> requestsByCollection(String collectionId) {
    throw UnimplementedError();
    // return box.watch().map((_) => _filter(collectionId)).startWith(_filter(collectionId));
  }

  Stream<Request?> request(String id) {
    throw UnimplementedError();
    // return box.watch(key: id).map((event) => event.value as Request?).startWith(box.get(id));
  }

  Future<Request?> getRequest(String id) async {
    return _requests.where((r) => r.id == id).singleOrNull;
  }

  Future<void> save(Request request) async {
    return _requests.add(request);
  }

  Future<void> delete(String id) async {
    return _requests.removeWhere((r) => r.id == id);
  }
}
