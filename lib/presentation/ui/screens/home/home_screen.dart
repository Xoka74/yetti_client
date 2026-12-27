import 'package:yetti_client/presentation/routing/app_router.gr.dart';
import 'package:yetti_client/presentation/ui/screens/home/bloc/home_cubit.dart';
import 'package:yetti_client/presentation/ui/screens/home/bloc/home_state.dart';
import 'package:yetti_client/presentation/ui/screens/home/components/home_view.dart';
import 'package:yetti_client/presentation/ui/screens/home/dependencies/home_screen_dependencies.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class HomeScreen extends StatelessWidget implements AutoRouteWrapper {
  const HomeScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => HomeScreenDependencies(child: this);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (context, state) async {
        if (state is HomeLoadedState) {
          await AutoRouter.of(context).popAndPush(RequestRoute(id: '1'));
        }
      },
      builder: (context, state) {
        return switch (state) {
          HomeLoadingState() => const Scaffold(
            body: RefreshProgressIndicator(),
          ),
          HomeLoadedState() => HomeView(
            tabs: state.tabs,
            activeTabIndex: state.activeTabIndex,
            onTabSelected: context.read<HomeCubit>().onTabSelected,
          ),
        };
      },
    );
  }
}
