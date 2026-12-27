sealed class HomeState {
  const HomeState();
}

final class HomeLoadingState extends HomeState {
  const HomeLoadingState();
}

final class HomeLoadedState extends HomeState {
  final List<String> tabs;
  final int activeTabIndex;

  const HomeLoadedState(
    this.tabs,
    this.activeTabIndex,
  );
}
