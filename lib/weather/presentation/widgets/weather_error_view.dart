import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/weather_failure.dart';
import '../../domain/bloc/weather_bloc.dart';
import '../../domain/bloc/weather_event.dart';

class WeatherErrorView extends StatelessWidget {
  const WeatherErrorView(this.failure, {super.key});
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
