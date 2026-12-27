import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/domain/models/request_settings.dart';

class RequestSettingsTab extends StatelessWidget {
  final RequestSettings settings;

  const RequestSettingsTab({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Text('Follow redirects'),
            Switch(
              value: settings.followRedirects,
              onChanged: (_){},
            ),
          ],
        ),
        const Text('Max redirects'),
        const Text('Timeout'),
      ],
    );
  }
}
