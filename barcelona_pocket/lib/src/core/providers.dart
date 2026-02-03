import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

/// Read the API key from:
/// flutter run --dart-define=OTM_KEY=xxxxx
final otmApiKeyProvider = Provider<String>((ref) {
  const key = String.fromEnvironment('OTM_KEY');
  if (key.isEmpty) {
    throw Exception('Missing OTM_KEY. Run with --dart-define=OTM_KEY=YOUR_KEY');
  }
  return key;
});