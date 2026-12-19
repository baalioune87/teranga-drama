import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// « Continuer à regarder » — positions de lecture stockées localement.
class WatchProgressService {
  static const _key = 'watch_progress';

  Future<void> save(Episode ep, {required int positionSec}) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonDecode(prefs.getString(_key) ?? '{}') as Map<String, dynamic>;
    data['${ep.seriesId}_S${ep.season}E${ep.number}'] = positionSec;
    await prefs.setString(_key, jsonEncode(data));
  }

  Future<int> get(Episode ep) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonDecode(prefs.getString(_key) ?? '{}') as Map<String, dynamic>;
    return (data['${ep.seriesId}_S${ep.season}E${ep.number}'] as num?)?.toInt() ?? 0;
  }
}
