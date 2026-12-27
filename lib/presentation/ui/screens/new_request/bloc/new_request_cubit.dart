import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:yetti_client/presentation/ui/screens/new_request/bloc/new_request_state.dart';

@injectable
class NewRequestCubit extends Cubit<NewRequestState> {
  NewRequestCubit() : super(const NewRequestIdleState());

  // Future<void> on
}
