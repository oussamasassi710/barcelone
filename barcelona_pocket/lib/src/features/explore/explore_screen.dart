import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../widgets/poi_list_tile.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final poisProvider = StreamProvider((ref) {
  return ref.watch(poiRepositoryProvider).watchPois();
});

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poisAsync = ref.watch(poisProvider);
    final q = ref.watch(searchQueryProvider).trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Barcelona')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search places (e.g. museum, park, sagrada...)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: poisAsync.when(
              data: (pois) {
                if (pois.isEmpty) {
                  return const Center(
                   child: Text(
                        'No offline data yet.\nGo to Downloads and download the Barcelona pack.',
                        textAlign: TextAlign.center,
                      ),
                  );
                }

                final filtered = q.isEmpty
                    ? pois
                    : pois.where((p) {
                        final hay = '${p.name} ${p.kinds}'.toLowerCase();
                        return hay.contains(q);
                      }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No results.'));
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final poi = filtered[i];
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
          ),
        ],
      ),
    );
  }
}