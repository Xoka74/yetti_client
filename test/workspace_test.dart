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

class _Repository implements RequestRepository {
  @override
  Future<Request?> getRequest(String id) async => Request(
    id: id, name: 'List users', url: 'https://api.example.com/users?page=1&limit=20',
    collectionId: 'demo', method: 'GET', body: null, queryParams: const {},
    headers: const {}, settings: const RequestSettings(),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #sendRequest) {
      return Future.value(const Response(data: '{"users":[{"name":"Sam","id":1}]}',
        size: 33, contentType: mime.ContentType.json, headers: {},
        statusCode: 200, time: 0.083));
    }
    return super.noSuchMethod(invocation);
  }
}

// fvm flutter test --dart-define=SCREENSHOTS=true test/workspace_test.dart
void main() {
  const capture = bool.fromEnvironment('SCREENSHOTS');
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    locator.registerFactoryParam<RequestCubit, String, dynamic>((id, _) => RequestCubit(_Repository(), id));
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
}
