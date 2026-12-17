import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'db/city_db_entity.dart';

class CityLocalStorage {
  const CityLocalStorage(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'cities.v1';

  Future<List<CityDbEntity>> load() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return const [];

    final rows = jsonDecode(raw);
    if (rows is! List) {
      throw const FormatException('Некорректный список городов');
    }
    final cities = rows.map(CityDbEntity.fromJson).toList();
    if (cities.map((city) => city.id).toSet().length != cities.length) {
      throw const FormatException('Повторяющиеся города');
    }
    return cities;
  }

  Future<void> save(List<CityDbEntity> cities) {
    // Один ключ сохраняет порядок и отметки избранного вместе.
    return _preferences.setString(_key, jsonEncode(cities));
  }
}
