import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../widgets/poi_list_tile.dart';

final favoritePoisProvider = StreamProvider((ref) {
  return ref.watch(poiRepositoryProvider).watchFavoritePois();
});

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favsAsync = ref.watch(favoritePoisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favsAsync.when(
        data: (favs) {
          if (favs.isEmpty) {
            return const Center(child: Text('No favorites yet.'));
          }
          return ListView.separated(
            itemCount: favs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final poi = favs[i];
              return PoiListTile(
                poi: poi,
                onTap: () => context.push('/poi/${Uri.encodeComponent(poi.xid)}'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}