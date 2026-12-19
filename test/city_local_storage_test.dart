import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:weather_app/cities/data/location_service.dart';
import 'package:weather_app/cities/domain/location_failure.dart';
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

  final network = _Network();
  var now = DateTime.utc(2026);
  CityRepositoryImpl open({_Gps? gps}) => CityRepositoryImpl(
    CityService(network, apiKey: 'test'),
    CityLocalStorage(preferences, now: () => now),
    location: LocationService(platform: gps),
  );

  setUp(() {
    network.paths.clear();
    network.error = null;
    now = DateTime.utc(2026);
  });

  test('Кэш переживает перезапуск и не перекрывает ошибку ключа', () async {
    expect((await open().findCities('Томск')).single.isCached, isFalse);
    now = now.add(const Duration(minutes: 9));
    expect((await open().findCities(' томск ')).single.isCached, isTrue);
    expect(network.paths, ['/find']);
    now = now.add(const Duration(minutes: 1));
    network.error = WeatherFailure.invalidApiKey;
    await expectLater(
      open().findCities('Томск'),
      throwsA(WeatherFailure.invalidApiKey),
    );
    network.error = WeatherFailure.connection;
    expect((await open().findCities('Томск')).single.isCached, isTrue);
    now = now.add(const Duration(days: 1));
    await expectLater(
      open().findCities('Томск'),
      throwsA(WeatherFailure.connection),
    );
    expect(network.paths.length, 4);
  });

  test(
    'Храним только 10 запросов, повреждение кэша не затрагивает список',
    () async {
      final repo = open();
      await CityLocalStorage(preferences).save([city]);
      for (var i = 0; i < 11; i++) {
        await repo.findCities('city$i');
      }
      expect((await repo.findCities('city0')).single.isCached, isFalse);
      expect((await repo.findCities('city10')).single.isCached, isTrue);
      preferences.values['citySearch.v1'] = '{';
      expect((await repo.findCities('city10')).single.isCached, isFalse);
      expect((await repo.loadCities()).favoriteIds, {1});
    },
  );

  test('Геолокация запрашивает разрешение, округляет координаты и не пишет их в кэш', () async {
    final gps = _Gps();
    final result = await open(gps: gps).findNearbyCity();
    expect(result.name, 'Томск');
    expect(gps.requests, 1);
    expect(network.paths, ['/weather']);
    expect(network.params['lat'], '56.49');
    expect(network.params['lon'], '84.95');
    expect(preferences.values, isEmpty);
  });

  test('Отключённая служба, отказ и таймаут не запускают HTTP', () async {
    final gps = _Gps()..enabled = false;
    final repo = open(gps: gps);
    await expectLater(repo.findNearbyCity(), throwsA(LocationFailure.disabled));
    expect(gps.requests, 0);
    gps
      ..enabled = true
      ..answer = LocationPermission.denied;
    await expectLater(repo.findNearbyCity(), throwsA(LocationFailure.denied));
    gps.answer = LocationPermission.deniedForever;
    await expectLater(
      repo.findNearbyCity(),
      throwsA(LocationFailure.deniedForever),
    );
    gps
      ..answer = LocationPermission.whileInUse
      ..timeout = true;
    await expectLater(repo.findNearbyCity(), throwsA(LocationFailure.timeout));
    expect(network.paths, isEmpty);
  });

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
  WeatherFailure? error;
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
    if (error != null) throw error!;
    final city = {
      'id': 1,
      'name': 'Томск',
      'sys': {'country': 'RU'},
      'main': {'temp': temp},
    };
    return path == '/find'
        ? {
            'list': [city],
          }
        : city;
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

class _Gps extends GeolocatorPlatform {
  bool enabled = true;
  bool timeout = false;
  int requests = 0;
  LocationPermission answer = LocationPermission.whileInUse;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.denied;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return answer;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (timeout) throw TimeoutException('gps');
    return Position(
      latitude: 56.488,
      longitude: 84.948,
      timestamp: DateTime.utc(2026),
      accuracy: 300,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}
