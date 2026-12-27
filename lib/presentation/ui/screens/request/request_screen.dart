import 'package:flutter/services.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_cubit.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/request/request_view.dart';
import 'package:yetti_client/presentation/ui/screens/request/dependencies/request_screen_dependencies.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class RequestScreen extends StatelessWidget implements AutoRouteWrapper {
  final String id;

  const RequestScreen({
    super.key,
    @pathParam this.id = '1',
  });

  @override
  Widget wrappedRoute(BuildContext context) => RequestScreenDependencies(
    id: id,
    child: this,
  );

  Future<void> _save(BuildContext context) async {
    final cubit = context.read<RequestCubit>();
    final state = cubit.state;
    if (state is! RequestLoadedState) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await cubit.requestRepository.saveRequest(state.request);
      if (messenger.mounted) messenger.showSnackBar(const SnackBar(content: Text('Request saved locally')));
    } on Exception {
      if (messenger.mounted) messenger.showSnackBar(const SnackBar(content: Text('Could not save request')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, meta: true): () => _save(context),
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _save(context),
        },
        child: Focus(
          autofocus: true,
          child: BlocBuilder<RequestCubit, RequestState>(
            builder: (context, state) => switch (state) {
              RequestLoadingState() => const Text('Loading'),
              RequestNotFoundState() => const Text('NotFound'),
              RequestErrorState() => const Text('Error'),
              RequestLoadedState() => RequestView(
                state: state,
                onSendPressed: context.read<RequestCubit>().sendRequest,
                onUrlChanged: context.read<RequestCubit>().onUrlChanged,
                onMethodChanged: context.read<RequestCubit>().onMethodChanged,
                onResponseSave: context.read<RequestCubit>().saveResponse,
                onResponseClear: context.read<RequestCubit>().clearResponse,
                onHeadersChanged: context.read<RequestCubit>().onHeadersChanged,
              ),
            },
          ),
        ),
      ),
    );
  }
}
