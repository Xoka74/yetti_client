import 'dart:convert';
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
    if (response.contentType == ContentType.binary) return _BinaryPreview(response.size);
    final raw = SingleChildScrollView(child: SelectableText(response.data));
    if (response.contentType == ContentType.json) {
      try {
        final parsed = jsonDecode(response.data);
        if (parsed is! Map && parsed is! List) return raw;
      } on FormatException {
        return raw;
      }
    }
    return switch (response.contentType) {
      ContentType.unknown || ContentType.text => raw,
      ContentType.json => JsonView.string(response.data),
      ContentType.html => InAppWebView(
        initialData: InAppWebViewInitialData(data: response.data),
      ),
      ContentType.binary => _BinaryPreview(response.size),
    };
  }
}

class _BinaryPreview extends StatelessWidget {
  final int size;

  const _BinaryPreview(this.size);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Binary content (${(size / 1024).toStringAsFixed(2)} KB) — use Save to download the raw bytes.'),
    );
  }
}
