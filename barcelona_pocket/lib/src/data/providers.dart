import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import 'database.dart';
import 'otm_api.dart';
import 'poi_repository.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
});

final otmApiProvider = Provider<OtmApi>((ref) {
  final dio = ref.watch(dioProvider);
  return OtmApi(dio);
});

final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final poiRepositoryProvider = Provider<PoiRepository>((ref) {
  return PoiRepository(
    db: ref.watch(dbProvider),
    api: ref.watch(otmApiProvider),
  );
});