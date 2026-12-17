import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/cities/data/city_local_storage.dart';
import 'package:weather_app/cities/data/db/city_db_entity.dart';

void main() {
  final preferences = _Preferences();
  const city = CityDbEntity(
    id: 1,
    name: 'Томск',
    country: 'RU',
    temperature: -5.7,
    isFavorite: true,
  );

  setUp(() => preferences.values.clear());

  test(
    'Первый запуск, запись, повторное чтение и удаление последнего города',
    () async {
      final storage = CityLocalStorage(preferences);
      expect(await storage.load(), isEmpty);
      await storage.save([city]);
      final restored = await CityLocalStorage(preferences).load();
      expect(restored.single.toJson(), city.toJson());
      await storage.save([]);
      expect(await storage.load(), isEmpty);
    },
  );

  test('Повреждённый список не затирается при чтении', () async {
    final storage = CityLocalStorage(preferences);
    await storage.save([city]);
    final key = preferences.values.keys.single;
    for (final raw in ['{', '{}', '[{"name": "Томск"}]']) {
      preferences.values[key] = raw;
      await expectLater(storage.load(), throwsFormatException);
      expect(preferences.values[key], raw);
    }
    await storage.save([city, city]);
    await expectLater(storage.load(), throwsFormatException);
  });
}

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}
