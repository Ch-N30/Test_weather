import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/bloc/weather_bloc.dart';
import '../domain/bloc/weather_state.dart';
import 'widgets/weather_city_bar.dart';
import 'widgets/weather_content.dart';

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
                      children: [WeatherCityBar(state), WeatherContent(state)],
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
}
