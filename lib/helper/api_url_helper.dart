import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resolves [AppConstants.baseUrl] for the current runtime (e.g. Android emulator host).
class ApiUrlHelper {
  static const String _resolvedBaseUrlPrefKey = 'resolved_api_base_url';
  static const String _cacheGenerationKey = 'api_cache_generation';
  static const int _cacheGeneration = 2;

  /// Android emulators cannot reach the host via 127.0.0.1; use 10.0.2.2 instead.
  static String resolveBaseUrl([String? base]) {
    var resolved = (base ?? AppConstants.baseUrl).trim();
    if (kDebugMode && GetPlatform.isAndroid) {
      if (resolved.contains('127.0.0.1')) {
        resolved = resolved.replaceFirst('127.0.0.1', '10.0.2.2');
      } else if (resolved.contains('localhost')) {
        resolved = resolved.replaceFirst('localhost', '10.0.2.2');
      }
    }
    return resolved;
  }

  /// Drops prefs API cache when the API host changes (e.g. dev → local).
  static Future<void> invalidateStaleCacheIfNeeded(SharedPreferences prefs) async {
    final current = resolveBaseUrl();
    final previous = prefs.getString(_resolvedBaseUrlPrefKey);
    final storedGeneration = prefs.getInt(_cacheGenerationKey) ?? 1;
    final shouldClear = (previous != null && previous != current) ||
        storedGeneration < _cacheGeneration;

    if (shouldClear) {
      final staleKeys = prefs.getKeys().where(
        (key) => key.startsWith('/api/v1/provider') && key.contains('::lang:'),
      );
      for (final key in staleKeys) {
        await prefs.remove(key);
      }
      if (kDebugMode) {
        debugPrint(
          'Cleared local API cache (base: ${previous ?? 'unset'} → $current).',
        );
      }
    }
    await prefs.setString(_resolvedBaseUrlPrefKey, current);
    await prefs.setInt(_cacheGenerationKey, _cacheGeneration);
  }

  static void logResolvedBaseUrlForDebug() {
    if (!kDebugMode) return;
    debugPrint('API BASE_URL => ${resolveBaseUrl()}');
  }
}
