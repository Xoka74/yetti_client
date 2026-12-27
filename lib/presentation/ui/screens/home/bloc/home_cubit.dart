import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:yetti_client/presentation/ui/screens/home/bloc/home_state.dart';
import 'package:yetti_client/utils/bloc_extensions.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeLoadingState()) {
    _loadState();
  }

  Future<void> _loadState() async {
    emit(
      const HomeLoadedState(
        ['Sample', 'Request'],
        0,
      ),
    );
  }

  Future<void> onTabSelected(int selected) async {
    return ensureState<HomeLoadedState>((state) {
      if (selected == state.activeTabIndex) {
        return;
      }

      return emit(HomeLoadedState(state.tabs, selected));
    });
  }
}
