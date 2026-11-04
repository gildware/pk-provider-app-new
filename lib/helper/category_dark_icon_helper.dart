import 'dart:convert';

import 'package:flutter/services.dart';

class CategoryDarkIconHelper {
  CategoryDarkIconHelper._();

  static Map<String, String>? _bySlug;
  static Future<void>? _loading;

  static Future<void> ensureLoaded() {
    return _loading ??= _load();
  }

  static Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/json/category_dark_icons.json');
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        _bySlug = decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      } else {
        _bySlug = const {};
      }
    } catch (_) {
      _bySlug = const {};
    }
  }

  static String? urlForSlug(String? slug) {
    final key = slug?.trim();
    if (key == null || key.isEmpty) {
      return null;
    }
    return _bySlug?[key];
  }
}
