import 'package:yetti_client/presentation/ui/screens/collections/models/collection_ui_model.dart';

sealed class CollectionsState {
  const CollectionsState();
}

final class CollectionsLoadingState extends CollectionsState {
  const CollectionsLoadingState();
}

final class CollectionsLoadedState extends CollectionsState {
  final List<CollectionUiModel> collections;

  const CollectionsLoadedState(this.collections);
}

final class CollectionsErrorState extends CollectionsState {
  const CollectionsErrorState();
}
