import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../data/providers.dart';
import '../../widgets/poi_list_tile.dart';

final mapPoisProvider = StreamProvider((ref) {
  return ref.watch(poiRepositoryProvider).watchPois();
});

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poisAsync = ref.watch(mapPoisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: poisAsync.when(
        data: (pois) {
          const center = LatLng(41.3851, 2.1734);

          if (pois.isEmpty) {
            return const Center(
              child: Text('No offline POIs. Download the pack first.'),
            );
          }

          return FlutterMap(
            options: const MapOptions(
              initialCenter: center,
              initialZoom: 12.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                // This is fine on Android; on web it’s ignored
                userAgentPackageName: 'com.example.barcelona_pocket',
              ),
              MarkerLayer(
                markers: [
                  for (final p in pois)
                    Marker(
                      point: LatLng(p.lat, p.lon),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => context.push('/poi/${Uri.encodeComponent(p.xid)}'),
                        child: const Icon(Icons.location_on, size: 36),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}