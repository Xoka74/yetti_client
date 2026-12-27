import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

extension BlocExtensions<State> on BlocBase<State> {
  Future<void> ensureState<T>(FutureOr Function(T) action) async {
    final current = state;

    if (current is T) {
      await action(current);
    }
  }
}
