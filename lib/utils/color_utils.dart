import 'package:material_ui/material_ui.dart';

class ColorUtils {
  static Color fromStatusCode(int statusCode) {
    return switch (statusCode) {
      >= 200 && < 300 => Colors.green,
      >= 300 && < 400 => Colors.yellow,
      >= 400 && < 500 => Colors.redAccent,
      >= 500 && < 600 => Colors.red,
      _ => Colors.black,
    };
  }
}
