import 'package:yetti_client/presentation/ui/screens/collections/bloc/collections_cubit.dart';
import 'package:yetti_client/presentation/ui/screens/collections/bloc/collections_state.dart';
import 'package:yetti_client/presentation/ui/screens/collections/dependencies/collections_dependencies.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CollectionsView extends StatelessWidget {
  const CollectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CollectionsDependencies(
      child: BlocBuilder<CollectionsCubit, CollectionsState>(
        builder: (context, state) {
          return switch (state) {
            CollectionsLoadingState() => const Text('Loading'),
            CollectionsLoadedState() => ListView.builder(
              itemCount: state.collections.length,
              itemBuilder: (context, index) {
                final collection = state.collections[index];

                return TextButton(
                  onPressed: () {},
                  child: Text(collection.name),
                );
              },
            ),
            CollectionsErrorState() => const Text('Error'),
          };
        },
      ),
    );
  }
}
