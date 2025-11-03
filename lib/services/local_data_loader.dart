import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class LocalDataLoader {
  const LocalDataLoader();

  Future<Map<String, dynamic>> loadJson(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return json.decode(raw) as Map<String, dynamic>;
  }
}
