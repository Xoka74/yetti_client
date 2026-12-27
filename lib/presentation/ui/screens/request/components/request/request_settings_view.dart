import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/headers/request_headers_tab.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/request/request_settings_tab.dart';

class RequestSettingsView extends StatefulWidget {
  final Request request;
  final Function(Map<String, String>) onHeadersChange;

  const RequestSettingsView({
    super.key,
    required this.request,
    required this.onHeadersChange,
  });

  @override
  State<RequestSettingsView> createState() => _RequestSettingsViewState();
}

class _RequestSettingsViewState extends State<RequestSettingsView> with TickerProviderStateMixin {
  late final TabController _tabController;

  final _tabs = [
    'Params',
    'Body',
    'Headers',
    'Auth',
    'Variables',
    'Settings',
  ];

  @override
  void initState() {
    _tabController = TabController(length: _tabs.length, vsync: this);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          // Compact labels so all six tabs (down to "Settings") stay fully
          // visible inside the glass panel even at the 800x600 minimum size.
          labelPadding: const EdgeInsets.symmetric(horizontal: 8),
          labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
          controller: _tabController,
          tabs: [..._tabs.map((tab) => Tab(text: tab))],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _Parameters(url: widget.request.url),
              const Text('Body'),
              RequestHeadersTab(
                headers: widget.request.headers,
                onHeadersChange: widget.onHeadersChange,
              ),
              const Text('Auth'),
              const Text('Variables'),
              RequestSettingsTab(
                settings: widget.request.settings,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();

    super.dispose();
  }
}

class _Parameters extends StatelessWidget {
  final String url;
  const _Parameters({required this.url});

  @override
  Widget build(BuildContext context) {
    final params = Uri.tryParse(url)?.queryParametersAll ?? {};
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Query parameters', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(child: Text('Key')),
            Expanded(child: Text('Value')),
          ],
        ),
        const Divider(),
        if (params.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Add parameters to the URL to see them here.'),
          ),
        for (final entry in params.entries)
          for (final value in entry.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: SelectableText(entry.key)),
                  Expanded(child: SelectableText(value)),
                ],
              ),
            ),
      ],
    );
  }
}
