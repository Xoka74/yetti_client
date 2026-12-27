import 'package:yetti_client/di/injectable.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RequestScreenDependencies extends StatelessWidget {
  final Widget child;
  final String id;

  const RequestScreenDependencies({
    super.key,
    required this.child,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestCubit>(
      create: (_) => locator<RequestCubit>(param1: id),
      child: child,
    );
  }
}
