import 'package:yetti_client/domain/models/new_request_data.dart';

sealed class NewRequestState {
  final NewRequestData data;

  const NewRequestState(this.data);
}

final class NewRequestIdleState extends NewRequestState {
  const NewRequestIdleState() : super(const NewRequestData());
}
