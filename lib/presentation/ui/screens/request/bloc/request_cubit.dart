import 'dart:async';

import 'package:yetti_client/domain/models/request_snapshot.dart';
import 'package:yetti_client/domain/models/timeline.dart';
import 'package:yetti_client/domain/repositories/request_repository.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'package:yetti_client/utils/bloc_extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class RequestCubit extends Cubit<RequestState> {
  final String _id;
  final RequestRepository requestRepository;

  RequestCubit(
    this.requestRepository,
    @factoryParam this._id,
  ) : super(const RequestLoadingState()) {
    _getRequest();
  }

  Future<void> _getRequest() async {
    emit(const RequestLoadingState());
    try {
      final request = await requestRepository.getRequest(_id);

      emit(request == null ? const RequestNotFoundState() : RequestIdleState(request, const Timeline()));
    } catch (err) {
      emit(const RequestErrorState());
    }
  }

  Future<void> onMethodChanged(String? value) async {
    return ensureState<RequestLoadedState>((state) {
      final updatedRequest = state.request.copyWith(method: value);
      emit(state.copyWithRequest(updatedRequest));
    });
  }

  Future<void> onHeadersChanged(Map<String, String> value) async {
    return ensureState<RequestLoadedState>((state) {
      final updatedRequest = state.request.copyWith(headers: value);
      emit(state.copyWithRequest(updatedRequest));
    });
  }

  Future<void> onUrlChanged(String value) async {
    return ensureState<RequestLoadedState>((state) {
      final updatedRequest = state.request.copyWith(url: value);
      emit(state.copyWithRequest(updatedRequest));
    });
  }

  Future<void> clearResponse() async {
    return ensureState<RequestDoneState>((state) {
      return emit(RequestIdleState(state.request, state.timeLine));
    });
  }

  Future<void> clearTimeline() async {
    return ensureState<RequestLoadedState>((state) {
      // emit(state.copyWithRequest(updatedRequest));
    });
  }

  Future<void> saveResponse() async {
    return ensureState<RequestDoneState>((state) {
      return requestRepository.saveResponse(state.response);
    });
  }

  RequestCancellation? _pending;

  void cancelRequest() {
    _pending?.cancel();
    _pending = null;
    final current = state;
    if (current is RequestPendingState) emit(RequestIdleState(current.request, current.timeLine));
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }

  Future<void> sendRequest() => ensureState<RequestLoadedState>((snapshot) async {
    if (_pending != null) return;
    final cancellation = _pending = RequestCancellation();
    emit(RequestPendingState(snapshot.request, snapshot.timeLine));
    try {
      final response = await requestRepository.sendRequest(snapshot.request, cancellation: cancellation);
      if (cancellation.isCancelled || isClosed) return;
      final current = state as RequestLoadedState;

      emit(
        RequestDoneState(
          response,
          current.request,
          current.timeLine.append(RequestSnapshot(request: snapshot.request, response: response)),
        ),
      );
    } on Exception catch (err) {
      if (cancellation.isCancelled || isClosed) return;
      final current = state as RequestLoadedState;
      emit(RequestProcessErrorState(current.request, current.timeLine, err.toString()));
    } finally {
      if (_pending == cancellation) _pending = null;
    }
  });

  Future<void> deleteRequest() =>
      ensureState<RequestLoadedState>((state) => requestRepository.deleteRequest(state.request.id));

  Future<void> saveRequest() => ensureState<RequestLoadedState>((state) => requestRepository.saveRequest(state.request));
}
