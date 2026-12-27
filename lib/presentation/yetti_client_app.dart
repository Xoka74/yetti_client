import 'package:yetti_client/presentation/routing/app_router.dart';
import 'package:material_ui/material_ui.dart';

class YettiClientApp extends StatefulWidget {
  const YettiClientApp({super.key});

  @override
  State<YettiClientApp> createState() => _YettiClientAppState();
}

class _YettiClientAppState extends State<YettiClientApp> {
  late final AppRouter _router;

  @override
  void initState() {
    _router = AppRouter();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router.config(),
    );
  }

  @override
  void dispose() {
    _router.dispose();

    super.dispose();
  }
}
