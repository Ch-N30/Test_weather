import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/bloc/weather_bloc.dart';
import '../../domain/bloc/weather_event.dart';
import '../../domain/bloc/weather_state.dart';

class WeatherCityBar extends StatelessWidget {
  const WeatherCityBar(this.state, {super.key});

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
