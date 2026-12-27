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
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      debugShowCheckedModeBanner: false,
    );
  }

  @override
  void dispose() {
    _router.dispose();

    super.dispose();
  }
}

/// Builds the Liquid Glass theme for [brightness].
///
/// Light mode is seeded from a deep indigo that stays readable on the pale
/// mint/blue/lavender backdrop; dark mode is seeded from a bright cyan that
/// pops against the deep teal/navy/purple backdrop. The scaffold color matches
/// the middle stop of each backdrop gradient so no seams show through.
ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: dark ? const Color(0xff22d3ee) : const Color(0xff4f46e5),
    brightness: brightness,
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: dark ? const Color(0xff111c30) : const Color(0xffe6f0ff),
    // Resolve to a real UI font on every platform; the test harness registers
    // these families too so screenshots render actual glyphs.
    fontFamily: 'Roboto',
    fontFamilyFallback: const <String>['.SF UI Text', '.SF UI Display', 'Segoe UI', 'Arial', 'Helvetica Neue', 'sans-serif'],
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorColor: colorScheme.primary,
      dividerColor: Colors.transparent,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(color: colorScheme.onInverseSurface),
    ),
  );
}
