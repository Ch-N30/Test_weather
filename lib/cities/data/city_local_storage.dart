import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'db/city_db_entity.dart';

class CityLocalStorage {
  CityLocalStorage(this._preferences, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final SharedPreferencesAsync _preferences;
  static const _key = 'cities.v1';

  final DateTime Function() _now;
  static const _searchKey = 'citySearch.v1';
  Future<void> _searchWrites = Future.value();

  Future<Map<String, dynamic>> _readSearchIndex() async {
    try {
      final raw = await _preferences.getString(_searchKey);
      if (raw != null) {
        final index = jsonDecode(raw);
        if (index is Map<String, dynamic>) return index;
      }
    } catch (_) {
      // Сбой необязательного кэша не должен блокировать поиск в сети.
    }
    return {};
  }

  Future<({Duration age, List<CityDbEntity> rows})?> cachedSearch(
    String key,
  ) async {
    final entry = (await _readSearchIndex())[key];
    if (entry case {'time': int time, 'rows': List rows}) {
      final elapsed = _now().millisecondsSinceEpoch - time;
      if (elapsed < 0 ||
          elapsed >= const Duration(days: 1).inMilliseconds ||
          rows.isEmpty) {
        return null;
      }
      try {
        return (
          age: Duration(milliseconds: elapsed),
          rows: rows.map(CityDbEntity.fromJson).toList(),
        );
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  Future<void> cacheSearch(String key, List<CityDbEntity> rows) {
    // Ответы разных запросов могут прийти одновременно.
    return _searchWrites = _searchWrites.then((_) async {
      try {
        final index = await _readSearchIndex();
        index.remove(key);
        if (rows.isNotEmpty) {
          index[key] = {'time': _now().millisecondsSinceEpoch, 'rows': rows};
        }
        while (index.length > 10) {
          index.remove(index.keys.first);
        }
        await _preferences.setString(_searchKey, jsonEncode(index));
      } catch (_) {
        // Результат от сервера полезен даже при ошибке записи кэша.
      }
    });
  }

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
