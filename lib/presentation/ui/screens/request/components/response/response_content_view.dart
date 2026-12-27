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
      ContentType.json => JsonView.string(response.data),
      ContentType.html => InAppWebView(
        initialData: InAppWebViewInitialData(data: response.data),
      ),
    };
  }
}
