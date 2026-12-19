import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/bloc/city_list_bloc.dart';
import '../domain/bloc/city_list_event.dart';
import '../domain/bloc/city_list_state.dart';
import '../domain/entities/city_entity.dart';
import 'widgets/city_list_content.dart';
import 'widgets/city_search_field.dart';

class CityListScreen extends StatelessWidget {
  const CityListScreen({super.key, required this.onCitySelected});

  final void Function(BuildContext, CityEntity) onCitySelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CityListBloc, CityListState>(
      builder: (context, state) {
        final bloc = context.read<CityListBloc>();
        return Scaffold(
          backgroundColor: const Color(0xFFEDF4FB),
          appBar: AppBar(
            title: const Text('Города'),
            actions: [
              if (state.cities.isNotEmpty)
                IconButton(
                  tooltip: 'Обновить температуру',
                  onPressed: state.isRefreshing
                      ? null
                      : () => bloc.add(const CityTemperaturesRequested()),
                  icon: state.isRefreshing
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          body: SafeArea(child: _body(context, state, bloc)),
        );
      },
    );
  }

  Widget _body(BuildContext context, CityListState state, CityListBloc bloc) {
    if (state.status == CityListStatus.loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Не удалось прочитать список городов'),
            TextButton(
              onPressed: () => bloc.add(const CityListRequested()),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }
    if (!state.isReady) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CitySearchField(),
        if (state.saveFailed) ...[
          const SizedBox(height: 12),
          const Text('Изменения пока не сохранены на устройстве'),
          TextButton(
            onPressed: () => bloc.add(const CityListSaveRetried()),
            child: const Text('Сохранить ещё раз'),
          ),
        ],
        if (!state.isRefreshing && state.cities.any((city) => city.isCached))
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Не все данные обновились. Значок часов отмечает сохранённую температуру.',
            ),
          ),
        const SizedBox(height: 24),
        CityListContent(
          state: state,
          onCitySelected: (city) => onCitySelected(context, city),
          onFavoriteToggled: (id) => bloc.add(CityFavoriteToggled(id)),
          onCityRemoved: (id) => bloc.add(CityRemoved(id)),
        ),
      ],
    );
  }
}
