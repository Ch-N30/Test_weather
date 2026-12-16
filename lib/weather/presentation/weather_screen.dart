import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/bloc/weather_bloc.dart';
import '../domain/bloc/weather_event.dart';
import '../domain/bloc/weather_state.dart';
import '../domain/weather_repository.dart';
import 'widgets/current_weather.dart';
import 'widgets/daily_forecast.dart';
import 'widgets/hourly_forecast.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pop(context),
        tooltip: 'Назад',
        child: const Icon(Icons.arrow_back),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF86C5FA), Color(0xFFD3EAFF), Color(0xFFEDF4FB)],
            stops: [0, .4, .75],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: Color(0xFF102E50)),
                child: BlocBuilder<WeatherBloc, WeatherState>(
                  builder: (context, state) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      children: [_CityBar(state), _content(state)],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(WeatherState state) {
    return switch (state) {
      WeatherInitial(city: '') => const Padding(
        padding: EdgeInsets.fromLTRB(20, 96, 20, 16),
        child: Text(
          'Укажите город, чтобы посмотреть погоду и прогноз на 5 дней',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
      WeatherInitial() || WeatherLoading() => const Padding(
        padding: EdgeInsets.only(top: 120),
        child: Center(child: CircularProgressIndicator()),
      ),
      WeatherError(:final failure) => _WeatherError(failure),
      WeatherLoaded(:final report) => Column(
        children: [
          CurrentWeather(report.current),
          if (report.hourly.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Прогноз пока недоступен'),
            )
          else ...[
            HourlyForecast(report.hourly),
            const SizedBox(height: 14),
            DailyForecast(report.daily),
          ],
        ],
      ),
    };
  }
}

class _CityBar extends StatelessWidget {
  const _CityBar(this.state);

  final WeatherState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.location_on_rounded,
          size: 22,
          color: Color(0xFF164A80),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            state.city,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Обновить',
          color: const Color(0xFF163E6B),
          onPressed: state is WeatherLoading
              ? null
              : () => context.read<WeatherBloc>().add(const RefreshRequested()),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _WeatherError extends StatelessWidget {
  const _WeatherError(this.failure);
  final WeatherFailure failure;

  @override
  Widget build(BuildContext context) {
    final message = switch (failure) {
      WeatherFailure.invalidApiKey => 'OpenWeather не принял ключ API',
      WeatherFailure.cityNotFound => 'Город не найден',
      WeatherFailure.requestLimit =>
        'Лимит запросов исчерпан. Попробуйте позже',
      WeatherFailure.connection =>
        'Не удалось подключиться. Проверьте интернет',
      WeatherFailure.invalidData => 'Сервис прислал некорректные данные',
      WeatherFailure.unavailable => 'Сервис погоды временно недоступен',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                context.read<WeatherBloc>().add(const RefreshRequested()),
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }
}
