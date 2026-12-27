import 'package:yetti_client/di/injectable.dart';
import 'package:yetti_client/presentation/ui/screens/home/bloc/home_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreenDependencies extends StatelessWidget {
  final Widget child;

  const HomeScreenDependencies({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => locator<HomeCubit>(),
      child: child,
    );
  }
}
