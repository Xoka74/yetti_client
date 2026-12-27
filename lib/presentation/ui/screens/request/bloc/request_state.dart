import 'package:yetti_client/domain/models/request.dart';
import 'package:yetti_client/domain/models/response.dart';
import 'package:yetti_client/domain/models/timeline.dart';

sealed class RequestState {
  const RequestState();
}

final class RequestLoadingState extends RequestState {
  const RequestLoadingState();
}

final class RequestNotFoundState extends RequestState {
  const RequestNotFoundState();
}

final class RequestErrorState extends RequestState {
  const RequestErrorState();
}

sealed class RequestLoadedState extends RequestState {
  final Request request;
  final Timeline timeLine;

  const RequestLoadedState(this.request, this.timeLine);

  RequestLoadedState copyWithRequest(Request newRequest);
}

final class RequestIdleState extends RequestLoadedState {
  const RequestIdleState(super.request, super.timeLine);

  @override
  RequestIdleState copyWithRequest(Request newRequest) => RequestIdleState(newRequest, timeLine);
}

final class RequestPendingState extends RequestLoadedState {
  const RequestPendingState(super.request, super.timeLine);

  @override
  RequestPendingState copyWithRequest(Request newRequest) => RequestPendingState(newRequest, timeLine);
}

final class RequestDoneState extends RequestLoadedState {
  final Response response;

  const RequestDoneState(this.response, super.request, super.timeLine);

  @override
  RequestDoneState copyWithRequest(Request newRequest) => RequestDoneState(response, newRequest, timeLine);
}

final class RequestProcessErrorState extends RequestLoadedState {
  final String message;

  const RequestProcessErrorState(
    super.request,
    super.timeLine,
    this.message,
  );

  @override
  RequestProcessErrorState copyWithRequest(Request newRequest) =>
      RequestProcessErrorState(newRequest, timeLine, message);
}
