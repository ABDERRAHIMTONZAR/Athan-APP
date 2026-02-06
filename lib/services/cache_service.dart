import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer.dart';

class CacheService {
  static const _dateKey = "prayers_date";
  static const _dataKey = "prayers_data";
  static const _latKey = "lat";
  static const _lngKey = "lng";

  static Future<void> save(
    double lat,
    double lng,
    List<Prayer> prayers,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString(_dateKey, DateTime.now().toIso8601String());
    prefs.setDouble(_latKey, lat);
    prefs.setDouble(_lngKey, lng);

    prefs.setString(
      _dataKey,
      jsonEncode(
        prayers
            .map((p) => {"name": p.name, "time": p.time})
            .toList(),
      ),
    );
  }

  static Future<List<Prayer>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_dataKey);

    if (data == null) return null;

    final list = jsonDecode(data) as List;
    return list
        .map((e) => Prayer(
              name: e["name"],
              time: e["time"],
            ))
        .toList();
  }

  static Future<bool> isToday() async {
    final prefs = await SharedPreferences.getInstance();
    final date = prefs.getString(_dateKey);
    if (date == null) return false;

    final saved = DateTime.parse(date);
    final now = DateTime.now();

    return saved.year == now.year &&
        saved.month == now.month &&
        saved.day == now.day;
  }
}
