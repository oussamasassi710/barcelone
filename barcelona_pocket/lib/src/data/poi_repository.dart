import 'package:drift/drift.dart';
import 'database.dart';
import 'otm_api.dart';

class PoiRepository {
  PoiRepository({required this.db, required this.api});

  final AppDatabase db;
  final OtmApi api;

  static const cityIdBarcelona = 'barcelona';

  Stream<List<Poi>> watchPois() => db.watchAllPois();
  Stream<List<Poi>> watchFavoritePois() => db.watchFavoritePois();
  Stream<Poi?> watchPoi(String xid) => db.watchPoi(xid);
  Stream<bool> watchIsFavorite(String xid) => db.watchIsFavorite(xid);

  Future<void> toggleFavorite(String xid) => db.toggleFavorite(xid);

  Stream<Download?> watchDownload() => db.watchDownload(cityIdBarcelona);

  Future<void> clearAll() async {
    await db.clearFavorites();
    await db.clearPois();
    await db.clearDownload(cityIdBarcelona);
  }

  Future<void> downloadBarcelonaPack({
  required void Function(int progress, int total) onProgress,
  required void Function(String message) onMessage,
}) async {
    await db.upsertDownload(
      DownloadsCompanion.insert(
        cityId: cityIdBarcelona,
        status: 'downloading',
        progress: 0,
        total: 0,
        message: const Value(null),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    final items = await api.radiusBarcelona(radius: 7000, limit: 200);
    final xids = items
        .where((e) => e.name.trim().isNotEmpty)
        .map((e) => e.xid)
        .toList();

    final total = xids.length;

    await db.upsertDownload(
      DownloadsCompanion.insert(
        cityId: cityIdBarcelona,
        status: 'downloading',
        progress: 0,
        total: total,
        message: const Value(null),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    for (var i = 0; i < xids.length; i++) {
      final xid = xids[i];
      try {
        if (i > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
        }
        final detail = await api.placeDetail(xid);

        await db.upsertPoi(
          PoisCompanion.insert(
            xid: detail.xid,
            name: detail.name.isEmpty ? 'Unnamed place' : detail.name,
            lat: detail.lat,
            lon: detail.lon,
            kinds: detail.kinds,
            description: Value(detail.description),
            imageUrl: Value(detail.imageUrl),
            address: Value(detail.addressLine),
            website: Value(detail.website),
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      } catch (e) {
        onMessage('Some items failed (last: $e)');
      }

      await db.upsertDownload(
        DownloadsCompanion.insert(
          cityId: cityIdBarcelona,
          status: 'downloading',
          progress: i + 1,
          total: total,
          message: const Value(null),
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }

    await db.upsertDownload(
      DownloadsCompanion.insert(
        cityId: cityIdBarcelona,
        status: 'done',
        progress: total,
        total: total,
        message: const Value(null),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}