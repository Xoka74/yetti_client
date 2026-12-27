import 'package:yetti_client/domain/models/collection.dart';

abstract class CollectionRepository {
  Stream<List<Collection>> get collectionStream;
  
  Future<void> createCollection();
}