import 'package:material_ui/material_ui.dart';

class RequestHeadersTab extends StatefulWidget {
  final Map<String, String> headers;
  final Function(Map<String, String>) onHeadersChange;

  const RequestHeadersTab({
    super.key,
    required this.headers,
    required this.onHeadersChange,
  });

  @override
  State<RequestHeadersTab> createState() => _RequestHeadersTabState();
}

class _RequestHeadersTabState extends State<RequestHeadersTab> {
  late final ValueNotifier<Map<String, String>> _listenable;

  @override
  void initState() {
    _listenable = ValueNotifier(widget.headers);
    _listenable.addListener(_listener);

    super.initState();
  }

  void _listener() => widget.onHeadersChange(_listenable.value);

  void _addHeader() {
    _listenable.value = Map.from(_listenable.value)..addEntries([const MapEntry('', '')]);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _listenable,
      builder: (context, value, _) {
        return Column(
          children: [
            Table(
              children: [
                const TableRow(
                  children: [
                    Text('Name'),
                    Text('Value'),
                  ],
                ),
                ...value.entries.map(
                  (entry) => TableRow(
                    children: [Text(entry.key), Text(entry.value)],
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: _addHeader,
              child: const Text('Add Header'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _listenable.removeListener(_listener);
    super.dispose();
  }
}
