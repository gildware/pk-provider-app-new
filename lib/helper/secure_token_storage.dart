import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureTokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      // Keep auth tokens on-device only; do not sync via iCloud Keychain.
      synchronizable: false,
    ),
  );

  static const String _tokenKey = 'auth_access_token';
  static const String _legacyPrefsKey = 'demand_token';

  /// Marks that secure storage has been initialized on this install.
  /// SharedPreferences is wiped on uninstall while the iOS Keychain is not, so
  /// the absence of this flag reliably signals a fresh install.
  static const String _installInitializedKey = 'secure_storage_install_initialized';

  /// Companion marker stored in secure storage so a cloud backup cannot restore
  /// only SharedPreferences and skip the fresh-install session purge.
  static const String _installMarkerKey = 'secure_storage_install_marker';

  static String _memoryCache = '';
  static bool _freshInstallHandled = false;

  static String cachedToken() => _memoryCache;

  static Future<void> preload(SharedPreferences sharedPreferences) async {
    if (!_freshInstallHandled && await _isFreshInstall(sharedPreferences)) {
      _freshInstallHandled = true;
      await sharedPreferences.remove(_legacyPrefsKey);
      await _storage.delete(key: _tokenKey);
      _memoryCache = '';
      await _markInstallInitialized(sharedPreferences);
      return;
    }

    await _migrateLegacy(sharedPreferences);
    _memoryCache = await _storage.read(key: _tokenKey) ?? '';
  }

  static Future<bool> _isFreshInstall(SharedPreferences sharedPreferences) async {
    final prefsInitialized = sharedPreferences.getBool(_installInitializedKey) ?? false;
    if (!prefsInitialized) {
      return true;
    }

    final marker = await _storage.read(key: _installMarkerKey);
    return marker == null || marker.isEmpty;
  }

  static Future<void> _markInstallInitialized(SharedPreferences sharedPreferences) async {
    await sharedPreferences.setBool(_installInitializedKey, true);
    await _storage.write(key: _installMarkerKey, value: '1');
  }

  static Future<void> _migrateLegacy(SharedPreferences sharedPreferences) async {
    final legacy = sharedPreferences.getString(_legacyPrefsKey);
    if (legacy != null && legacy.isNotEmpty) {
      await _storage.write(key: _tokenKey, value: legacy);
      await sharedPreferences.remove(_legacyPrefsKey);
    }
  }

  static Future<void> writeToken(String token) async {
    _memoryCache = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<void> deleteToken() async {
    _memoryCache = '';
    await _storage.delete(key: _tokenKey);
  }

  static void evictToken() {
    _memoryCache = '';
    unawaited(_storage.delete(key: _tokenKey));
  }
}
