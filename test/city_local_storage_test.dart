import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/cities/data/city_local_storage.dart';
import 'package:weather_app/cities/data/city_repository_impl.dart';
import 'package:weather_app/cities/data/city_service.dart';
import 'package:weather_app/cities/data/db/city_db_entity.dart';
import 'package:weather_app/core/network_service.dart';
import 'package:weather_app/core/weather_failure.dart';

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

  test('Повторный запуск сохраняет порядок, температуры и избранное', () async {
    final storage = CityLocalStorage(preferences);
    final service = CityService(_Network(), apiKey: 'test');
    await storage.save([
      city,
      const CityDbEntity(
        id: 2,
        name: 'Омск',
        country: 'RU',
        temperature: 0,
        isFavorite: false,
      ),
    ]);
    final repository = CityRepositoryImpl(service, storage);
    final data = await repository.loadCities();
    expect(data.cities.map((c) => c.id), [1, 2]);
    expect(data.favoriteIds, {1});
    expect(data.cities.every((c) => c.isCached), isTrue);
    await repository.saveCities(data);
    expect((await storage.load()).first.toJson(), city.toJson());
  });

  test('Обновление идёт по ID без прогноза и проверяет main.temp', () async {
    final network = _Network();
    final repository = CityRepositoryImpl(
      CityService(network, apiKey: 'test'),
      CityLocalStorage(preferences),
    );
    expect(await repository.getTemperature(42), -3.5);
    expect(network.paths, ['/weather']);
    expect(network.params['id'], '42');
    expect(network.params['units'], 'metric');
    expect(network.params.containsKey('q'), isFalse);
    network.temp = double.nan;
    await expectLater(
      repository.getTemperature(42),
      throwsA(WeatherFailure.invalidData),
    );
  });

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

class _Network extends Fake implements NetworkService {
  double temp = -3.5;
  final paths = <String>[];
  Map<String, dynamic> params = {};

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    paths.add(path);
    params = queryParameters ?? {};
    return {
      'main': {'temp': temp},
    };
  }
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
