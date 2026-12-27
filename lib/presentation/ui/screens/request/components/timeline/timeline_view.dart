import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/domain/models/timeline.dart';

class TimelineView extends StatelessWidget {
  final Timeline timeline;

  const TimelineView({
    super.key,
    required this.timeline,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          // onPressed: context.read<RequestCubit>(),
          onPressed: () {},
          child: const Text('clear'),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: timeline.requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = timeline.requests[index];

              return Text(item.request.name);
            },
          ),
        ),
      ],
    );
  }
}
