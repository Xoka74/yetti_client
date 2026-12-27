import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:yetti_client/data/db/yetti_database.dart';

@module
abstract class DatabaseModule {
  /// Single shared SQLite database, stored in the app support directory.
  @singleton
  @preResolve
  Future<Database> get database async {
    final supportDirectory = await getApplicationSupportDirectory();
    final directory = Directory('${supportDirectory.path}${Platform.pathSeparator}yetti_client');
    if (!directory.existsSync()) await directory.create(recursive: true);

    return openYettiDatabase('${directory.path}${Platform.pathSeparator}yetti_client.db');
  }
}
