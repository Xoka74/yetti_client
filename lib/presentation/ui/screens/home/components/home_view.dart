import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

class HomeView extends StatefulWidget {
  final List<String> tabs;
  final int activeTabIndex;
  final Function(int)? onTabSelected;

  const HomeView({
    super.key,
    required this.tabs,
    required this.activeTabIndex,
    this.onTabSelected,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(
      length: widget.tabs.length,
      initialIndex: widget.activeTabIndex,
      vsync: this,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: TabBar(
          controller: _tabController,
          tabs: [...widget.tabs.map((tab) => Text(tab))],
          onTap: widget.onTabSelected,
        ),
      ),
      body: const AutoRouter(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();

    super.dispose();
  }
}
