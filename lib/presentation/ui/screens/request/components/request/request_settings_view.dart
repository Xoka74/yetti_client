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
          controller: _tabController,
          tabs: [..._tabs.map((tab) => Tab(text: tab))],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              const Text('Params'),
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
