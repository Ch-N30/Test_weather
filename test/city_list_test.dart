import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/cities/domain/bloc/city_list_bloc.dart';
import 'package:weather_app/cities/domain/bloc/city_list_event.dart';
import 'package:weather_app/cities/domain/city_repository.dart';
import 'package:weather_app/cities/domain/entities/city_entity.dart';
import 'package:weather_app/cities/domain/entities/city_list_entity.dart';
import 'package:weather_app/cities/domain/get_city_temperature_use_case.dart';
import 'package:weather_app/cities/domain/load_cities_use_case.dart';
import 'package:weather_app/cities/domain/save_cities_use_case.dart';
import 'package:weather_app/cities/presentation/widgets/city_tile.dart';
import 'package:weather_app/core/weather_failure.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/weather/domain/get_weather_use_case.dart';
import 'package:weather_app/weather/domain/weather_repository.dart';

const _first = CityEntity(id: 1, name: 'Омск', country: 'RU', temperature: -4);
const _second = CityEntity(
  id: 2,
  name: 'Самара',
  country: 'RU',
  temperature: 6,
);

void main() {
  test(
    'Добавление, избранное, дубликаты и удаление переживают перезапуск',
    () async {
      final cities = _Cities();
      final first = cities.open();
      await Future<void>.delayed(Duration.zero);
      first
        ..add(const CityAdded(_first))
        ..add(const CityAdded(_second))
        ..add(const CityAdded(_first))
        ..add(const CityFavoriteToggled(1));
      await Future<void>.delayed(Duration.zero);
      await first.close();

      final second = cities.open();
      await Future<void>.delayed(Duration.zero);
      expect(second.state.cities.map((c) => c.id), [1, 2]);
      expect(second.state.favoriteIds, {1});
      expect(second.state.cities.every((c) => c.isCached), isTrue);
      second.add(const CityRemoved(1));
      await Future<void>.delayed(Duration.zero);
      cities.pending[1]!.complete(-20);
      cities.pending[2]!.complete(9);
      await Future<void>.delayed(Duration.zero);
      await second.close();

      final third = cities.open();
      await Future<void>.delayed(Duration.zero);
      expect(third.state.favoriteIds, isEmpty);
      expect(third.state.cities.single.id, 2);
      expect(third.state.cities.single.temperature, 9);
      cities.pending[2]!.complete(9);
      await Future<void>.delayed(Duration.zero);
      expect(third.state.cities.single.isCached, isFalse);
      await third.close();
    },
  );

  test(
    'Выбор из кэша сохраняет город сразу и затем обновляет температуру',
    () async {
      final cities = _Cities();
      final bloc = cities.open();
      await Future<void>.delayed(Duration.zero);
      bloc.add(CityAdded(_first.withTemperature(-5, isCached: true)));
      await Future<void>.delayed(Duration.zero);
      expect(cities.stored.cities.single.temperature, -5);
      expect(bloc.state.cities.single.isCached, isTrue);
      cities.pending[1]!.complete(7);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.cities.single.isCached, isFalse);
      await bloc.close();
      expect(cities.stored.cities.single.temperature, 7);
    },
  );

  test('Поздний ответ не заменяет заново добавленный город', () async {
    final cities = _Cities()..stored = const CityListEntity(cities: [_first]);
    final bloc = cities.open();
    await Future<void>.delayed(Duration.zero);
    bloc
      ..add(const CityRemoved(1))
      ..add(CityAdded(_first.withTemperature(11)))
      ..add(const CityFavoriteToggled(1));
    await Future<void>.delayed(Duration.zero);
    cities.pending[1]!.complete(-40);
    await Future<void>.delayed(Duration.zero);
    expect(cities.stored.cities.single.temperature, 11);
    expect(cities.stored.favoriteIds, {1});
    await bloc.close();
  });

  test('Медленная запись не перезаписывает последнюю отметку', () async {
    final gate = Completer<void>();
    final cities = _Cities()..gate = gate;
    final bloc = cities.open();
    await Future<void>.delayed(Duration.zero);
    bloc
      ..add(const CityAdded(_first))
      ..add(const CityFavoriteToggled(1));
    await Future<void>.delayed(Duration.zero);
    expect(cities.writes, 1);
    expect(bloc.state.favoriteIds, {1});
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(cities.writes, 2);
    expect(cities.stored.favoriteIds, {1});
    await bloc.close();
  });

  testWidgets('Сбой чтения не стирает список, сбой записи допускает повтор', (
    tester,
  ) async {
    final cities = _Cities()..failRead = true;
    await _show(tester, cities);
    expect(find.text('Повторить'), findsOneWidget);
    expect(cities.writes, 0);
    cities.failRead = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    cities.failWrite = true;
    await tester.enterText(find.byType(TextField), 'Омск');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Омск').last);
    await tester.pumpAndSettle();
    expect(find.byType(CityTile), findsOneWidget);
    cities.failWrite = false;
    await tester.tap(find.text('Сохранить ещё раз'));
    await tester.pumpAndSettle();
    expect(cities.stored.cities.single.id, 1);
    expect(find.text('Сохранить ещё раз'), findsNothing);
  });

  testWidgets(
    'Кэш серый, обновление по городам независимо, повтор меняет цвет',
    (tester) async {
      final cities = _Cities()
        ..stored = const CityListEntity(
          cities: [_first, _second],
          favoriteIds: {1},
        );
      await _show(tester, cities, initialCity: 'Москва');
      expect(find.byIcon(Icons.schedule_rounded), findsNWidgets(2));
      expect(find.byTooltip('Убрать из избранного'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(_color(tester, '-4°'), const Color(0xFF5F6978));
      cities.pending[1]!.complete(-20);
      cities.pending[2]!.completeError(WeatherFailure.connection);
      await tester.pumpAndSettle();
      expect(_color(tester, '-20°'), const Color(0xFF1854B7));
      expect(_color(tester, '6°'), const Color(0xFF5F6978));
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
      expect(cities.stored.favoriteIds, {1});

      await tester.tap(find.byTooltip('Обновить температуру'));
      await tester.pump();
      cities.pending[1]!.complete(-20);
      cities.pending[2]!.complete(38);
      await tester.pumpAndSettle();
      expect(_color(tester, '38°'), const Color(0xFFC32D32));
      expect(find.byIcon(Icons.schedule_rounded), findsNothing);
      expect(cities.stored.cities.last.temperature, 38);
    },
  );
}

Color? _color(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

Future<void> _show(
  WidgetTester tester,
  _Cities cities, {
  String initialCity = '',
}) async {
  await tester.pumpWidget(
    WeatherApp(
      cityRepository: cities,
      getWeather: GetWeatherUseCase(_Weather()),
      initialCity: initialCity,
    ),
  );
  await tester.pump();
  await tester.pump();
}

class _Weather extends Fake implements WeatherRepository {}

class _Cities implements CityRepository {
  @override
  Future<CityEntity> findNearbyCity() => throw UnimplementedError();

  CityListEntity stored = const CityListEntity();
  final pending = <int, Completer<double>>{};
  bool failRead = false;
  bool failWrite = false;
  int writes = 0;
  Completer<void>? gate;

  CityListBloc open() => CityListBloc(
    LoadCitiesUseCase(this),
    SaveCitiesUseCase(this),
    GetCityTemperatureUseCase(this),
  )..add(const CityListRequested());

  @override
  Future<List<CityEntity>> findCities(String query) async => [_first];

  @override
  Future<CityListEntity> loadCities() async {
    if (failRead) throw const FormatException();
    return CityListEntity(
      cities: [
        for (final city in stored.cities)
          city.withTemperature(city.temperature, isCached: true),
      ],
      favoriteIds: stored.favoriteIds,
    );
  }

  @override
  Future<void> saveCities(CityListEntity data) async {
    writes++;
    if (failWrite) throw StateError('Нет места');
    if (writes == 1) await gate?.future;
    stored = data;
  }

  @override
  Future<double> getTemperature(int cityId) {
    final response = Completer<double>();
    pending[cityId] = response;
    return response.future;
  }
}
