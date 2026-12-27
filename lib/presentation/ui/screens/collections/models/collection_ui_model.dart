import 'package:yetti_client/domain/models/request.dart';

class CollectionUiModel {
  final String id;
  final String name;
  final List<Request> requests;

  CollectionUiModel({
    required this.id,
    required this.name,
    required this.requests,
  });
}
