import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_cubit.dart';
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
      RequestIdleState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 46, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('No response yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text('Send a request to see the response.'),
          ],
        ),
      ),
      RequestPendingState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            TextButton(onPressed: context.read<RequestCubit>().cancelRequest, child: const Text('Cancel')),
          ],
        ),
      ),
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
