import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/di/injectable.dart';
import 'package:yetti_client/domain/models/collection.dart';
import 'package:yetti_client/domain/repositories/collection_repository.dart';

/// DI resolves singletons eagerly during init, and FilePicker.platform is
/// only available with a registered plugin, so tests provide a fake.
class _FakeFilePicker extends FilePicker {}

void main() {
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory tempDir;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    FilePicker.platform = _FakeFilePicker();

    tempDir = await Directory.systemTemp.createTemp('yetti_di_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathProviderChannel, (
      call,
    ) async {
      if (call.method == 'getApplicationSupportDirectory') return tempDir.path;
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathProviderChannel, null);

    if (locator.isRegistered<Database>()) {
      locator<Database>().close();
    }
    await locator.reset();

    await tempDir.delete(recursive: true);
  });

  test('CollectionRepository resolves to one shared instance for all consumers', () async {
    await configureDependencies();

    final firstConsumer = locator<CollectionRepository>();
    final secondConsumer = locator<CollectionRepository>();

    expect(secondConsumer, same(firstConsumer));
  });

  test('two DI consumers observe a collection created through one of them', () async {
    await configureDependencies();

    final firstConsumer = locator<CollectionRepository>();
    final secondConsumer = locator<CollectionRepository>();

    final emissions = <List<Collection>>[];
    final subscription = secondConsumer.collectionStream.listen(emissions.add);
    await pumpEventQueue();

    await firstConsumer.createCollection();
    await pumpEventQueue();

    expect(emissions, hasLength(2));
    expect(emissions.first, hasLength(1));
    expect(emissions.last.map((collection) => collection.name), containsAll(['sample', 'New collection']));

    await subscription.cancel();
  });
}
