import 'package:yetti_client/domain/models/collection.dart';
import 'package:yetti_client/domain/repositories/collection_repository.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: CollectionRepository)
class CollectionRepositoryImpl implements CollectionRepository {
  @override
  Stream<List<Collection>> get collectionStream => Stream.value([
    Collection(
      id: '1',
      name: 'sample',
    ),
  ]);

  @override
  Future<void> createCollection() {
    throw UnimplementedError();
  }
}
