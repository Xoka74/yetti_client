import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/di/injectable.dart';
import 'package:yetti_client/presentation/yetti_client_app.dart';
import 'package:yetti_client/domain/enums/content_type.dart' as mime;
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/request_settings.dart';
import 'package:yetti_client/domain/models/response.dart';
import 'package:yetti_client/domain/repositories/request_repository.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_cubit.dart';

/// In-memory [RequestRepository] fixture.
///
/// By default [sendRequest] completes immediately with a canned JSON
/// response. [holdNextSend] makes the next send stay pending until the test
/// cancels it, so the pending/cancel UI can be exercised.
class _Repository implements RequestRepository {
  Completer<Response>? _heldSend;
  RequestCancellation? lastCancellation;

  void holdNextSend() => _heldSend = Completer<Response>();

  @override
  Future<Request?> getRequest(String id) async => Request(
    id: id, name: 'List users', url: 'https://api.example.com/users?page=1&limit=20',
    collectionId: 'demo', method: 'GET', body: null, queryParams: const {},
    headers: const {}, settings: const RequestSettings(),
  );

  @override
  Future<Response> sendRequest(Request request, {RequestCancellation? cancellation}) {
    lastCancellation = cancellation;
    final held = _heldSend;
    if (held != null) {
      _heldSend = null;
      return held.future;
    }
    return Future.value(const Response(data: '{"users":[{"name":"Sam","id":1}]}',
      size: 33, contentType: mime.ContentType.json, headers: {},
      statusCode: 200, time: 0.083));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

late _Repository _repo;

// fvm flutter test --dart-define=SCREENSHOTS=true test/workspace_test.dart
void main() {
  const capture = bool.fromEnvironment('SCREENSHOTS');
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    locator.registerFactoryParam<RequestCubit, String, dynamic>((id, _) => RequestCubit(_repo = _Repository(), id));
    if (!capture) return;
    final font = File(Platform.isMacOS ? '/System/Library/Fonts/Supplemental/Arial.ttf' : 'C:/Windows/Fonts/arial.ttf');
    final bytes = ByteData.sublistView(await font.readAsBytes());
    for (final family in ['Roboto', '.SF UI Text', '.SF UI Display', 'Segoe UI', 'Arial']) {
      await (FontLoader(family)..addFont(Future.value(bytes))).load();
    }
    // Material icons ship with the Flutter SDK cache; without this the icons
    // render as tofu boxes in screenshots. resolvedExecutable is
    // <root>/bin/cache/artifacts/engine/<platform>/flutter_tester.
    final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
    final icons = File('${artifacts.path}/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final iconBytes = ByteData.sublistView(await icons.readAsBytes());
      await (FontLoader('MaterialIcons')..addFont(Future.value(iconBytes))).load();
    }
  });
  tearDownAll(() => locator.reset());

  for (final mode in Brightness.values) {
    for (final size in [const Size(800, 600), const Size(1280, 800)]) {
      final name = '${mode.name}-${size.width.toInt()}x${size.height.toInt()}';
      testWidgets(name, (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.platformBrightnessTestValue = mode;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final key = GlobalKey();
        await tester.pumpWidget(RepaintBoundary(key: key, child: const YettiClientApp()));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsWidgets);
        expect(Theme.of(tester.element(find.byType(TextField).first)).brightness, mode);
        expect(find.text('page'), findsOneWidget);
        await tester.tap(find.text('Send'));
        await tester.pumpAndSettle();
        expect(find.text('200'), findsOneWidget);
        if (capture) {
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            final file = File('build/screenshots/$name.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(png!.buffer.asUint8List());
          });
        }
      });
    }
  }

  testWidgets('pending request shows progress with Cancel and returns to idle', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YettiClientApp());
    await tester.pumpAndSettle();
    _repo.holdNextSend();

    await tester.tap(find.text('Send'));
    await tester.pump();
    // Pending state: progress indicator plus a working Cancel action.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    // Cancelling drops back to the idle design and the flag was cancelled.
    expect(find.text('No response yet'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(_repo.lastCancellation?.isCancelled, isTrue);
  });
}
