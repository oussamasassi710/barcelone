import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

class DownloadUiState {
  const DownloadUiState({
    this.running = false,
    this.lastMessage,
  });

  final bool running;
  final String? lastMessage;

  DownloadUiState copyWith({bool? running, String? lastMessage}) {
    return DownloadUiState(
      running: running ?? this.running,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

class DownloadController extends StateNotifier<DownloadUiState> {
  DownloadController(this._ref) : super(const DownloadUiState());

  final Ref _ref;

  Future<void> downloadBarcelona() async {
    if (state.running) return;
    state = state.copyWith(running: true, lastMessage: null);

    final repo = _ref.read(poiRepositoryProvider);

    try {
      await repo.downloadBarcelonaPack(
        onProgress: (_, __) {},
        onMessage: (m) => state = state.copyWith(lastMessage: m),
      );
    } finally {
      state = state.copyWith(running: false);
    }
  }

  Future<void> clearAll() async {
    final repo = _ref.read(poiRepositoryProvider);
    await repo.clearAll();
  }
}

final downloadControllerProvider =
    StateNotifierProvider<DownloadController, DownloadUiState>((ref) {
  return DownloadController(ref);
});