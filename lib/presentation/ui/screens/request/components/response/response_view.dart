import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/response/response_loaded_view.dart';

class ResponseView extends StatelessWidget {
  final RequestLoadedState state;
  final VoidCallback? onResponseSave;
  final VoidCallback? onResponseClear;

  const ResponseView({
    super.key,
    required this.state,
    this.onResponseSave,
    this.onResponseClear,
  });

  @override
  Widget build(BuildContext context) {
    final current = state;

    return switch (current) {
      RequestIdleState() => const Center(child: Text('Idle')),
      RequestPendingState() => const Center(child: RefreshProgressIndicator()),
      RequestDoneState() => ResponseLoadedView(
        response: current.response,
        timeline: current.timeLine,
        onResponseSave: onResponseSave,
        onResponseClear: onResponseClear,
      ),
      RequestProcessErrorState() => Center(child: Text(current.message)),
    };
  }
}
