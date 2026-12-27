import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_json_view/flutter_json_view.dart';
import 'package:yetti_client/domain/models/response.dart';
import 'package:yetti_client/domain/enums/content_type.dart';

class ResponseContentView extends StatelessWidget {
  final Response response;

  const ResponseContentView({
    super.key,
    required this.response,
  });

  @override
  Widget build(BuildContext context) {
    return switch (response.contentType) {
      ContentType.unknown => const Text('unknown'),
      ContentType.json => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: JsonView.string(response.data, theme: _jsonTheme(Theme.of(context))),
      ),
      ContentType.html => InAppWebView(
        initialData: InAppWebViewInitialData(data: response.data),
      ),
    };
  }
}

/// Builds a [JsonViewTheme] that follows the active app theme.
///
/// Light mode gets a pale surface with deep, saturated token colors; dark
/// mode keeps a near-black slab with bright pastel tokens so every JSON
/// value stays readable on the glass panel.
JsonViewTheme _jsonTheme(ThemeData theme) {
  final dark = theme.brightness == Brightness.dark;
  final textColor = dark ? const Color(0xffe2e8f0) : const Color(0xff1f2937);
  final keyColor = dark ? const Color(0xffc4b5fd) : const Color(0xff6d28d9);
  final numberColor = dark ? const Color(0xff93c5fd) : const Color(0xff1d4ed8);
  final boolColor = dark ? const Color(0xff86efac) : const Color(0xff15803d);
  final stringColor = dark ? const Color(0xfffcd34d) : const Color(0xffb45309);

  return JsonViewTheme(
    defaultTextStyle: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textColor,
    ),
    keyStyle: TextStyle(color: keyColor),
    doubleStyle: TextStyle(color: numberColor),
    intStyle: TextStyle(color: numberColor),
    boolStyle: TextStyle(color: boolColor),
    stringStyle: TextStyle(color: stringColor),
    closeIcon: Icon(Icons.arrow_drop_up, size: 18, color: textColor),
    openIcon: Icon(Icons.arrow_drop_down, size: 18, color: textColor),
    backgroundColor: dark ? const Color(0xff141826) : const Color(0xfff3f6fc),
  );
}
