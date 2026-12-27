import 'package:yetti_client/di/injectable.dart';
import 'package:yetti_client/presentation/ui/screens/collections/bloc/collections_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CollectionsDependencies extends StatelessWidget {
  final Widget child;

  const CollectionsDependencies({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => locator<CollectionsCubit>(),
      child: child,
    );
  }
}
