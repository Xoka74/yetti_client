import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/data/db/yetti_database.dart';
import 'package:yetti_client/data/repository_impls/collection_repository_impl.dart';
import 'package:yetti_client/domain/models/collection.dart';

void main() {
  late Directory tempDir;
  late String dbPath;
  late Database db;
  late CollectionRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('yetti_collection_repository_test');
    dbPath = '${tempDir.path}${Platform.pathSeparator}test.db';
    db = await openYettiDatabase(dbPath);
    repository = CollectionRepositoryImpl(db);
  });

  tearDown(() async {
    db.close();
    await tempDir.delete(recursive: true);
  });

  test('collectionStream emits the seeded sample collection', () async {
    final collections = await repository.collectionStream.first;

    expect(collections, hasLength(1));
    expect(collections.single.id, '1');
    expect(collections.single.name, 'sample');
  });

  test('createCollection inserts a collection and notifies the stream', () async {
    final emissions = <List<Collection>>[];
    final subscription = repository.collectionStream.listen(emissions.add);
    await pumpEventQueue();

    expect(emissions, hasLength(1));
    expect(emissions.single, hasLength(1));

    await repository.createCollection(name: 'Work');
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.last.map((collection) => collection.name), containsAll(['sample', 'Work']));

    await subscription.cancel();
  });

  test('createCollection uses a default name when none is given', () async {
    await repository.createCollection();

    final collections = await repository.collectionStream.first;
    expect(collections, hasLength(2));
    expect(collections.map((collection) => collection.name), contains('New collection'));
  });

  test('a create triggered from the first stream callback is not lost', () async {
    final emissions = <List<Collection>>[];
    final subscription = repository.collectionStream.listen((collections) async {
      emissions.add(collections);
      if (emissions.length == 1) {
        // Writes from the initial snapshot callback must be observed; a
        // stream that subscribes to changes only after delivering the
        // snapshot would drop this change.
        await repository.createCollection(name: 'From first callback');
      }
    });
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.first, hasLength(1));
    expect(emissions.last, hasLength(2));
    expect(emissions.last.map((collection) => collection.name), containsAll(['sample', 'From first callback']));

    await subscription.cancel();
  });

  test('collections survive a database restart', () async {
    await repository.createCollection(name: 'Work');

    db.close();
    db = await openYettiDatabase(dbPath);
    repository = CollectionRepositoryImpl(db);

    final collections = await repository.collectionStream.first;
    expect(collections.map((collection) => collection.name), containsAll(['sample', 'Work']));
  });
}
