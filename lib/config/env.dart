import 'package:flutter/services.dart';

class Env {
  static final Map<String, String> _values = {};

  static Future<void> load() async {
    try {
      final content = await rootBundle.loadString('.env');
      for (final line in content.split('\n')) {
        if (line.trim().isEmpty || line.startsWith('#')) continue;
        final parts = line.split('=');
        if (parts.length >= 2) {
          _values[parts[0].trim()] = parts.sublist(1).join('=').trim();
        }
      }
    } catch (_) {
      // .env not found, use defaults
    }
  }

  static String get(String key, [String defaultValue = '']) {
    return _values[key]?.isNotEmpty == true ? _values[key]! : defaultValue;
  }
}
