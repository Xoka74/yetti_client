import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/data/data_sources/request_data_source.dart';
import 'package:yetti_client/data/db/yetti_database.dart';
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/request_body.dart';
import 'package:yetti_client/domain/models/request_settings.dart';

void main() {
  late Directory tempDir;
  late String dbPath;
  late Database db;
  late RequestDataSource dataSource;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('yetti_request_source_test');
    dbPath = '${tempDir.path}${Platform.pathSeparator}test.db';
    db = await openYettiDatabase(dbPath);
    dataSource = RequestDataSource(db);
  });

  tearDown(() async {
    db.close();
    await tempDir.delete(recursive: true);
  });

  test('seeds the sample request with id 1 on a fresh database', () async {
    final sample = await dataSource.getRequest('1');

    expect(sample, isNotNull);
    expect(sample!.name, 'sample');
    expect(sample.url, 'https://google.com');
    expect(sample.collectionId, '1');
    expect(sample.method, 'GET');
    expect(sample.body, isNull);
    expect(sample.queryParams, isEmpty);
    expect(sample.headers, isEmpty);
    expect(sample.settings.followRedirects, isTrue);
    expect(sample.settings.maxRedirects, 5);
    expect(sample.settings.timeout, isNull);
  });

  test('requests stream emits the current requests immediately', () async {
    final requests = await dataSource.requests.first;

    expect(requests, hasLength(1));
    expect(requests.single.id, '1');
  });

  test('save inserts a new request and notifies the requests stream', () async {
    final emissions = <List<Request>>[];
    final subscription = dataSource.requests.listen(emissions.add);
    await pumpEventQueue();

    await dataSource.save(_newRequest(id: 'r1', name: 'First'));
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.last, hasLength(2));
    expect(emissions.last.map((request) => request.id), containsAll(['1', 'r1']));

    final stored = await dataSource.getRequest('r1');
    expect(stored, isNotNull);
    expect(stored!.name, 'First');

    await subscription.cancel();
  });

  test('save updates an existing request by id without creating duplicates', () async {
    await dataSource.save(_newRequest(id: '1', name: 'updated', url: 'https://example.com'));

    final stored = await dataSource.getRequest('1');
    expect(stored, isNotNull);
    expect(stored!.name, 'updated');
    expect(stored.url, 'https://example.com');

    final requests = await dataSource.requests.first;
    expect(requests, hasLength(1));
  });

  test('save persists body, query params, headers and settings', () async {
    final request = Request(
      id: 'r2',
      name: 'Full',
      url: 'https://example.com/api',
      collectionId: '1',
      method: 'POST',
      body: RequestBody('{"key": "value"}'),
      queryParams: const {'page': '1', 'q': 'test'},
      headers: const {'Authorization': 'Bearer token', 'Content-Type': 'application/json'},
      settings: const RequestSettings(followRedirects: false, maxRedirects: 10, timeout: Duration(seconds: 30)),
    );

    await dataSource.save(request);

    final stored = await dataSource.getRequest('r2');
    expect(stored, isNotNull);
    expect(stored!.body?.content, '{"key": "value"}');
    expect(stored.queryParams, request.queryParams);
    expect(stored.headers, request.headers);
    expect(stored.settings.followRedirects, isFalse);
    expect(stored.settings.maxRedirects, 10);
    expect(stored.settings.timeout, const Duration(seconds: 30));
  });

  test('delete removes the request and notifies the requests stream', () async {
    await dataSource.save(_newRequest(id: 'r1'));

    final emissions = <List<Request>>[];
    final subscription = dataSource.requests.listen(emissions.add);
    await pumpEventQueue();

    await dataSource.delete('r1');
    await pumpEventQueue();

    expect(await dataSource.getRequest('r1'), isNull);
    expect(emissions.last, hasLength(1));
    expect(emissions.last.single.id, '1');

    await subscription.cancel();
  });

  test('requestsByCollection emits only the requests of the given collection', () async {
    db.execute('INSERT INTO collections (id, name) VALUES (?, ?)', ['2', 'Second']);
    await dataSource.save(_newRequest(id: 'r1', collectionId: '2'));

    final second = await dataSource.requestsByCollection('2').first;
    expect(second, hasLength(1));
    expect(second.single.id, 'r1');

    final first = await dataSource.requestsByCollection('1').first;
    expect(first, hasLength(1));
    expect(first.single.id, '1');
  });

  test('request stream emits the request and follows changes by id', () async {
    final emissions = <Request?>[];
    final subscription = dataSource.request('1').listen(emissions.add);
    await pumpEventQueue();

    expect(emissions, hasLength(1));
    expect(emissions.single?.id, '1');

    final sample = emissions.single!;
    await dataSource.save(sample.copyWith(name: 'renamed'));
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.last!.name, 'renamed');

    await dataSource.delete('1');
    await pumpEventQueue();

    expect(emissions, hasLength(3));
    expect(emissions.last, isNull);

    await subscription.cancel();
  });

  test('a save triggered from the first stream callback is not lost', () async {
    final emissions = <List<Request>>[];
    final subscription = dataSource.requests.listen((requests) async {
      emissions.add(requests);
      if (emissions.length == 1) {
        // Writes from the initial snapshot callback must be observed; a
        // stream that subscribes to changes only after delivering the
        // snapshot would drop this change.
        await dataSource.save(_newRequest(id: 'r1', name: 'From first callback'));
      }
    });
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.first, hasLength(1));
    expect(emissions.last, hasLength(2));
    expect(emissions.last.map((request) => request.id), containsAll(['1', 'r1']));

    await subscription.cancel();
  });

  test('requests survive a database restart', () async {
    await dataSource.save(_newRequest(id: 'r1', name: 'Persisted'));

    db.close();
    db = await openYettiDatabase(dbPath);
    dataSource = RequestDataSource(db);

    final stored = await dataSource.getRequest('r1');
    expect(stored, isNotNull);
    expect(stored!.name, 'Persisted');
    expect(await dataSource.getRequest('1'), isNotNull);
  });

  test('deleted sample data is not reseeded after a restart', () async {
    await dataSource.delete('1');

    db.close();
    db = await openYettiDatabase(dbPath);
    dataSource = RequestDataSource(db);

    expect(await dataSource.getRequest('1'), isNull);
    expect(await dataSource.requests.first, isEmpty);
  });
}

Request _newRequest({
  String id = 'r1',
  String name = 'Request',
  String url = 'https://example.com',
  String collectionId = '1',
  String method = 'GET',
}) => Request(
  id: id,
  name: name,
  url: url,
  collectionId: collectionId,
  method: method,
  body: null,
  queryParams: const {},
  headers: const {},
  settings: const RequestSettings(),
);
