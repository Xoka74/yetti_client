import 'dart:async';

import 'package:yetti_client/domain/repositories/collection_repository.dart';
import 'package:yetti_client/domain/repositories/request_repository.dart';
import 'package:yetti_client/presentation/ui/screens/collections/bloc/collections_state.dart';
import 'package:yetti_client/presentation/ui/screens/collections/models/collection_ui_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

@injectable
class CollectionsCubit extends Cubit<CollectionsState> {
  final CollectionRepository collectionRepository;
  final RequestRepository requestRepository;

  late final StreamSubscription _subscription;

  CollectionsCubit(
    this.collectionRepository,
    this.requestRepository,
  ) : super(const CollectionsLoadingState()) {
    _loadState();
  }

  Future<void> _loadState() async {
    final stream = collectionRepository.collectionStream.switchMap(
      (collections) => CombineLatestStream.list(
        collections.map(
          (collection) => requestRepository
              .requestsByCollection(collection.id)
              .map(
                (event) => CollectionUiModel(
                  id: collection.id,
                  name: collection.name,
                  requests: event,
                ),
              ),
        ),
      ),
    );

    _subscription = stream.listen((event) => emit(CollectionsLoadedState(event)));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();

    return super.close();
  }
}
