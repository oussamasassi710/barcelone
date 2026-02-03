import 'package:drift/drift.dart';

import 'connection/connection.dart';

part 'database.g.dart';

class Pois extends Table {
  TextColumn get xid => text()();
  TextColumn get name => text()();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  TextColumn get kinds => text()();

  TextColumn get description => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get website => text().nullable()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {xid};
}

class Favorites extends Table {
  TextColumn get xid => text()();
  IntColumn get addedAt => integer()();

  @override
  Set<Column> get primaryKey => {xid};
}

class Downloads extends Table {
  TextColumn get cityId => text()();
  TextColumn get status => text()(); // none, downloading, done, error
  IntColumn get progress => integer()();
  IntColumn get total => integer()();
  TextColumn get message => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {cityId};
}

@DriftDatabase(tables: [Pois, Favorites, Downloads])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 1;

  // POIs
  Stream<List<Poi>> watchAllPois() {
    return (select(pois)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Stream<Poi?> watchPoi(String xid) {
    return (select(pois)..where((t) => t.xid.equals(xid))).watchSingleOrNull();
  }

  Future<void> upsertPoi(PoisCompanion poi) async {
    await into(pois).insertOnConflictUpdate(poi);
  }

  Future<void> clearPois() async => delete(pois).go();

  // Favorites
  Stream<List<Poi>> watchFavoritePois() {
    final q = select(pois).join([
      innerJoin(favorites, favorites.xid.equalsExp(pois.xid)),
    ])..orderBy([OrderingTerm.asc(pois.name)]);

    return q.watch().map((rows) => rows.map((r) => r.readTable(pois)).toList());
  }

  Stream<bool> watchIsFavorite(String xid) {
    final q = select(favorites)..where((t) => t.xid.equals(xid));
    return q.watch().map((list) => list.isNotEmpty);
  }

  Future<void> toggleFavorite(String xid) async {
    final existing =
        await (select(favorites)..where((t) => t.xid.equals(xid)))
            .getSingleOrNull();

    if (existing != null) {
      await (delete(favorites)..where((t) => t.xid.equals(xid))).go();
    } else {
      await into(favorites).insert(
        FavoritesCompanion.insert(
          xid: xid,
          addedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
  }

  Future<void> clearFavorites() async => delete(favorites).go();

  // Download state
  Stream<Download?> watchDownload(String cityId) {
    return (select(downloads)..where((t) => t.cityId.equals(cityId)))
        .watchSingleOrNull();
  }

  Future<void> upsertDownload(DownloadsCompanion d) async {
    await into(downloads).insertOnConflictUpdate(d);
  }

  Future<void> clearDownload(String cityId) async {
    await (delete(downloads)..where((t) => t.cityId.equals(cityId))).go();
  }
}