import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/domain/models/response.dart';
import 'package:yetti_client/domain/models/timeline.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/headers/response_headers_view.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/response/response_content_view.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/timeline/timeline_view.dart';
import 'package:yetti_client/utils/color_utils.dart';

class ResponseLoadedView extends StatefulWidget {
  final Response response;
  final Timeline timeline;
  final VoidCallback? onResponseSave;
  final VoidCallback? onResponseClear;

  const ResponseLoadedView({
    super.key,
    required this.response,
    required this.timeline,
    this.onResponseSave,
    this.onResponseClear,
  });

  @override
  State<ResponseLoadedView> createState() => _ResponseLoadedViewState();
}

class _ResponseLoadedViewState extends State<ResponseLoadedView> with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  final _tabs = [
    'Response',
    'Headers',
    'Timeline',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          controller: _tabController,
          tabs: [..._tabs.map((tab) => Tab(text: tab))],
        ),
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: widget.onResponseSave,
              child: const Text('Save'),
            ),
            TextButton(
              onPressed: widget.onResponseClear,
              child: const Text('Clear'),
            ),
            Text('${(widget.response.size / 1024).toStringAsFixed(2)}KB'),
            Text('${widget.response.time}s'),
            Text(
              widget.response.statusCode.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: ColorUtils.fromStatusCode(widget.response.statusCode),
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TabBarView(
              controller: _tabController,
              children: [
                ResponseContentView(
                  response: widget.response,
                ),
                HeadersView(response: widget.response),
                TimelineView(
                  timeline: widget.timeline,
                ),
              ],
            ),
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
