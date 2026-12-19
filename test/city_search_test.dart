import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/cities/domain/city_repository.dart';
import 'package:weather_app/cities/domain/location_failure.dart';
import 'package:weather_app/cities/domain/entities/city_entity.dart';
import 'package:weather_app/cities/domain/entities/city_list_entity.dart';
import 'package:weather_app/cities/presentation/widgets/city_search_result_tile.dart';
import 'package:weather_app/cities/presentation/widgets/city_tile.dart';
import 'package:weather_app/core/weather_failure.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/weather/domain/get_weather_use_case.dart';
import 'package:weather_app/weather/domain/weather_repository.dart';

const _city = CityEntity(id: 1, name: 'Томск', country: 'RU', temperature: 5);
const _delay = Duration(milliseconds: 400);

void main() {
  final field = find.byType(TextField);

  testWidgets('Поиск ждёт два символа и 400 мс после последнего ввода', (
    tester,
  ) async {
    final cities = await _openScreen(tester);
    await tester.enterText(field, 'Т');
    await tester.pump(_delay);
    expect(find.text('Введите минимум 2 символа'), findsOneWidget);
    await tester.enterText(field, 'То');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(field, ' Том ');
    await tester.pump(const Duration(milliseconds: 399));
    expect(cities.queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(cities.queries, ['Том']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    cities.pending.single.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Города не найдены'), findsOneWidget);
  });

  testWidgets('Поздний ответ и ошибка после очистки не возвращают подсказки', (
    tester,
  ) async {
    final cities = await _openScreen(tester, initialCity: 'Омск');
    await tester.pump(_delay);
    await tester.enterText(field, 'Томск');
    await tester.pump(_delay);
    expect(cities.queries, ['Омск', 'Томск']);
    cities.pending[1].complete([_city]);
    await tester.pumpAndSettle();
    cities.pending[0].complete([]);
    await tester.pumpAndSettle();
    expect(find.byType(CitySearchResultTile), findsOneWidget);

    await tester.enterText(field, 'Москва');
    await tester.pump(_delay);
    await tester.tap(find.byTooltip('Очистить поиск'));
    await tester.pump();
    cities.pending.last.completeError(WeatherFailure.connection);
    await tester.pumpAndSettle();
    expect(find.text('Проверьте интернет'), findsNothing);
    expect(find.byType(CitySearchResultTile), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Выбор очищает поиск, ошибка поиска сохраняет избранное', (
    tester,
  ) async {
    final cities = await _openScreen(tester, initialCity: 'Томск');
    await tester.pump(_delay);
    cities.pending.single.complete([_city]);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CitySearchResultTile));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.byType(CitySearchResultTile), findsNothing);
    expect(find.byType(CityTile), findsOneWidget);

    await tester.enterText(field, 'Омск');
    await tester.pump(_delay);
    await tester.tap(find.byTooltip('В избранное'));
    await tester.pump();
    cities.pending.last.completeError(WeatherFailure.connection);
    await tester.pumpAndSettle();
    expect(find.text('Проверьте интернет'), findsOneWidget);
    expect(find.byTooltip('Убрать из избранного'), findsOneWidget);

    await tester.enterText(field, 'Томск');
    await tester.pump(_delay);
    cities.pending.last.complete([_city]);
    await tester.pumpAndSettle();
    final result = find.byType(CitySearchResultTile);
    expect(tester.widget<CitySearchResultTile>(result).isAdded, isTrue);
    await tester.drag(find.byType(CityTile), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<CitySearchResultTile>(result).isAdded, isFalse);
    expect(cities.queries, ['Томск', 'Омск', 'Томск']);
  });

  final locate = find.byTooltip('Найти город по геолокации');

  testWidgets('Геолокация только по кнопке, добавление только после выбора', (
    tester,
  ) async {
    final cities = await _openScreen(tester);
    expect(cities.locationRequests, 0);
    await tester.tap(locate);
    await tester.pump();
    expect(cities.locationRequests, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    cities.nearby.complete(_city);
    await tester.pumpAndSettle();
    expect(find.byType(CityTile), findsNothing);
    await tester.tap(find.byType(CitySearchResultTile));
    await tester.pumpAndSettle();
    expect(find.byType(CityTile), findsOneWidget);
    expect(locate, findsOneWidget);
    expect(cities.queries, isEmpty);
  });

  testWidgets('Отказ в геолокации оставляет ручной поиск и пометку кэша', (
    tester,
  ) async {
    final cities = await _openScreen(tester);
    await tester.tap(locate);
    await tester.pump();
    cities.nearby.completeError(LocationFailure.denied);
    await tester.pumpAndSettle();
    expect(find.textContaining('Нет доступа'), findsOneWidget);
    await tester.enterText(field, 'Том');
    await tester.pump(_delay);
    cities.pending.single.complete([_city.withTemperature(2, isCached: true)]);
    await tester.pumpAndSettle();
    expect(find.textContaining('Нет доступа'), findsNothing);
    expect(find.text('2°'), findsOneWidget);
    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    expect(cities.locationRequests, 1);
  });

  testWidgets('Ответ геолокации не вытесняет новый ручной запрос', (
    tester,
  ) async {
    final cities = await _openScreen(tester);
    await tester.tap(locate);
    await tester.pump();
    await tester.enterText(field, 'Омск');
    await tester.pump(_delay);
    cities.pending.single.complete([]);
    await tester.pumpAndSettle();
    cities.nearby.complete(_city);
    await tester.pumpAndSettle();
    expect(find.text('Города не найдены'), findsOneWidget);
    expect(find.text('Томск'), findsNothing);
  });

  testWidgets('При закрытии экрана таймер поиска отменяется', (tester) async {
    final cities = await _openScreen(tester, initialCity: 'Томск');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(_delay);
    expect(cities.queries, isEmpty);
  });
}

Future<_Cities> _openScreen(
  WidgetTester tester, {
  String initialCity = '',
}) async {
  final cities = _Cities();
  await tester.pumpWidget(
    WeatherApp(
      cityRepository: cities,
      getWeather: GetWeatherUseCase(_Weather()),
      initialCity: initialCity,
    ),
  );
  await tester.pump();
  return cities;
}

class _Cities implements CityRepository {
  final nearby = Completer<CityEntity>();
  int locationRequests = 0;

  @override
  Future<CityEntity> findNearbyCity() {
    locationRequests++;
    return nearby.future;
  }

  final queries = <String>[];
  final pending = <Completer<List<CityEntity>>>[];

  @override
  Future<CityListEntity> loadCities() async => const CityListEntity();

  @override
  Future<void> saveCities(CityListEntity data) async {}

  @override
  Future<double> getTemperature(int cityId) => throw UnimplementedError();

  @override
  Future<List<CityEntity>> findCities(String query) {
    queries.add(query);
    final response = Completer<List<CityEntity>>();
    pending.add(response);
    return response.future;
  }
}

class _Weather extends Fake implements WeatherRepository {}
