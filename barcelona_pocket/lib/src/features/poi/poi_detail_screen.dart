import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

final poiProvider = StreamProvider.family((ref, String xid) {
  return ref.watch(poiRepositoryProvider).watchPoi(xid);
});

final isFavoriteProvider = StreamProvider.family((ref, String xid) {
  return ref.watch(poiRepositoryProvider).watchIsFavorite(xid);
});

class PoiDetailScreen extends ConsumerWidget {
  const PoiDetailScreen({super.key, required this.xid});

  final String xid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poiAsync = ref.watch(poiProvider(xid));
    final favAsync = ref.watch(isFavoriteProvider(xid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place'),
        actions: [
          favAsync.when(
            data: (isFav) => IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              onPressed: () => ref.read(poiRepositoryProvider).toggleFavorite(xid),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          )
        ],
      ),
      body: poiAsync.when(
        data: (poi) {
          if (poi == null) return const Center(child: Text('Not found (offline).'));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (poi.imageUrl != null && poi.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: poi.imageUrl!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 220,
                      color: Colors.black12,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 220,
                      color: Colors.black12,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(poi.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                poi.kinds.replaceAll(',', ', '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (poi.address != null && poi.address!.isNotEmpty) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(poi.address!)),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (poi.description != null && poi.description!.isNotEmpty) ...[
                Text(poi.description!),
              ] else ...[
                const Text('No description available.'),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}