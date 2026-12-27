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

  Future<void> sendRequest() => ensureState<RequestLoadedState>((state) async {
    emit(RequestPendingState(state.request, state.timeLine));
    try {
      final response = await requestRepository.sendRequest(state.request);

      emit(
        RequestDoneState(
          response,
          state.request,
          state.timeLine.append(RequestSnapshot(request: state.request, response: response)),
        ),
      );
    } on Exception catch (err) {
      emit(RequestProcessErrorState(state.request, state.timeLine, err.toString()));
    }
  });

  Future<void> deleteRequest() =>
      ensureState<RequestLoadedState>((state) => requestRepository.deleteRequest(state.request.id));

  Future<void> saveRequest() => ensureState<RequestLoadedState>((state) => requestRepository.saveRequest(state.request));
}
