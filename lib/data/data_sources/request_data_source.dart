import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/request_body.dart';
import 'package:yetti_client/domain/models/request_settings.dart';

const _requestColumns = '''
  id, name, url, collection_id, method, body, query_params, headers,
  follow_redirects, max_redirects, timeout_ms
''';

@singleton
class RequestDataSource {
  final Database _db;

  RequestDataSource(this._db);

  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<List<Request>> get requests => _watch(() => _fetchRequests());

  Stream<List<Request>> requestsByCollection(String collectionId) => _watch(() => _fetchRequests(collectionId: collectionId));

  Stream<Request?> request(String id) => _watch(() => _fetchRequest(id));

  Future<Request?> getRequest(String id) async => _fetchRequest(id);

  /// Inserts or updates the request with the given id.
  Future<void> save(Request request) async {
    _db.execute(
      '''
      INSERT INTO requests
        ($_requestColumns)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT (id) DO UPDATE SET
        name = excluded.name,
        url = excluded.url,
        collection_id = excluded.collection_id,
        method = excluded.method,
        body = excluded.body,
        query_params = excluded.query_params,
        headers = excluded.headers,
        follow_redirects = excluded.follow_redirects,
        max_redirects = excluded.max_redirects,
        timeout_ms = excluded.timeout_ms
      ''',
      [
        request.id,
        request.name,
        request.url,
        request.collectionId,
        request.method,
        request.body?.content,
        jsonEncode(request.queryParams),
        jsonEncode(request.headers),
        request.settings.followRedirects ? 1 : 0,
        request.settings.maxRedirects,
        request.settings.timeout?.inMilliseconds,
      ],
    );

    _notifyChanged();
  }

  Future<void> delete(String id) async {
    _db.execute('DELETE FROM requests WHERE id = ?', [id]);

    _notifyChanged();
  }

  /// Emits the current value immediately, then again after every change.
  ///
  /// The change subscription is established before the initial snapshot is
  /// delivered, so writes triggered from the first listener callback are not
  /// lost. The subscription is cancelled when this stream is cancelled.
  Stream<T> _watch<T>(T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<void>? changeSubscription;

    controller = StreamController<T>(
      onListen: () {
        changeSubscription = _changes.stream.listen((_) => controller.add(read()));
        controller.add(read());
      },
      onCancel: () async {
        await changeSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  void _notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Request? _fetchRequest(String id) {
    final rows = _db.select('SELECT $_requestColumns FROM requests WHERE id = ?', [id]);
    if (rows.isEmpty) return null;

    return _mapRow(rows.first);
  }

  List<Request> _fetchRequests({String? collectionId}) {
    final rows = collectionId == null
        ? _db.select('SELECT $_requestColumns FROM requests ORDER BY name')
        : _db.select('SELECT $_requestColumns FROM requests WHERE collection_id = ? ORDER BY name', [collectionId]);

    return rows.map(_mapRow).toList();
  }

  Request _mapRow(Row row) => Request(
    id: row['id'] as String,
    name: row['name'] as String,
    url: row['url'] as String,
    collectionId: row['collection_id'] as String,
    method: row['method'] as String,
    body: row['body'] == null ? null : RequestBody(row['body'] as String),
    queryParams: _decodeMap(row['query_params'] as String),
    headers: _decodeMap(row['headers'] as String),
    settings: RequestSettings(
      followRedirects: (row['follow_redirects'] as int) != 0,
      maxRedirects: row['max_redirects'] as int,
      timeout: row['timeout_ms'] == null ? null : Duration(milliseconds: row['timeout_ms'] as int),
    ),
  );

  Map<String, String> _decodeMap(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map) return {};

    return decoded.map((key, value) => MapEntry('$key', '$value'));
  }
}
