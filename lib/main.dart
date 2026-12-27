import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/presentation/yetti_client_app.dart';
import 'package:yetti_client/di/injectable.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  PlatformInAppWebViewController.debugLoggingSettings.enabled = false;

  await _setupWindow();

  await configureDependencies();

  runApp(const YettiClientApp());
}

Future<void> _setupWindow() async {
  await WindowManager.instance.ensureInitialized();

  final minimumSize = const Size(800, 600);
  await WindowManager.instance.setMinimumSize(minimumSize);
}
