import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:yetti_client/domain/models/response.dart';

class HeadersView extends StatelessWidget {
  final Response response;

  const HeadersView({
    super.key,
    required this.response,
  });

  @override
  Widget build(BuildContext context) {
    final entries = response.headers.entries.toList();

    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];

        return Row(
          children: [
            Expanded(child: Text(entry.key)),
            const SizedBox(width: 10),
            Expanded(child: Text(entry.value.join(','))),
          ],
        );
      },
    );
  }
}
