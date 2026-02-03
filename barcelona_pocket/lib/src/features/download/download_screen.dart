import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'download_controller.dart';

final downloadDbProvider = StreamProvider((ref) {
  return ref.watch(poiRepositoryProvider).watchDownload();
});

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(downloadControllerProvider);
    final downloadAsync = ref.watch(downloadDbProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Barcelona Offline Pack', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            downloadAsync.when(
              data: (d) {
                final status = d?.status ?? 'none';
                final progress = d?.progress ?? 0;
                final total = d?.total ?? 0;

                final double pct =
    total <= 0 ? 0.0 : (progress / total).clamp(0.0, 1.0).toDouble();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Status: $status'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: status == 'downloading' ? pct : null),
                    const SizedBox(height: 8),
                    Text('Progress: $progress / $total'),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            if (ui.lastMessage != null) ...[
              const SizedBox(height: 12),
              Text('Note: ${ui.lastMessage}', style: const TextStyle(color: Colors.orange)),
            ],
            const Spacer(),
            FilledButton.icon(
              onPressed: ui.running
                  ? null
                  : () => ref.read(downloadControllerProvider.notifier).downloadBarcelona(),
              icon: const Icon(Icons.download),
              label: Text(ui.running ? 'Downloading...' : 'Download Barcelona Pack'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: ui.running
                  ? null
                  : () => ref.read(downloadControllerProvider.notifier).clearAll(),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear Offline Data'),
            ),
          ],
        ),
      ),
    );
  }
}