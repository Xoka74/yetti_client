import 'package:yetti_client/domain/models/request_snapshot.dart';

class Timeline {
  final List<RequestSnapshot> requests;

  const Timeline({this.requests = const []});

  Timeline append(RequestSnapshot snapshot) => Timeline(requests: [...requests, snapshot]);
}
