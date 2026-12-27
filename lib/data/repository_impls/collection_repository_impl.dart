import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/domain/models/collection.dart';
import 'package:yetti_client/domain/repositories/collection_repository.dart';

@Injectable(as: CollectionRepository)
class CollectionRepositoryImpl implements CollectionRepository {
  final Database _db;

  CollectionRepositoryImpl(this._db);

  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Collection>> get collectionStream => _watch(_fetchCollections);

  @override
  Future<void> createCollection({String name = 'New collection'}) async {
    _db.execute('INSERT INTO collections (id, name) VALUES (?, ?)', ['${DateTime.now().microsecondsSinceEpoch}', name]);

    _notifyChanged();
  }

  /// Emits the current value immediately, then again after every change.
  Stream<List<Collection>> _watch(List<Collection> Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  void _notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  List<Collection> _fetchCollections() {
    final rows = _db.select('SELECT id, name FROM collections ORDER BY name');

    return rows.map((row) => Collection(id: row['id'] as String, name: row['name'] as String)).toList();
  }
}
