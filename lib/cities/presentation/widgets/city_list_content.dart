import 'package:material_ui/material_ui.dart';

import '../../domain/bloc/city_list_state.dart';
import '../../domain/entities/city_entity.dart';
import 'city_section_title.dart';
import 'city_tile.dart';

class CityListContent extends StatelessWidget {
  const CityListContent({
    super.key,
    required this.state,
    required this.onCitySelected,
    required this.onFavoriteToggled,
    required this.onCityRemoved,
  });

  final CityListState state;
  final ValueChanged<CityEntity> onCitySelected;
  final ValueChanged<int> onFavoriteToggled;
  final ValueChanged<int> onCityRemoved;

  @override
  Widget build(BuildContext context) {
    if (state.cities.isEmpty) {
      return const Center(
        child: Text('Найдите город и добавьте его в список'),
      );
    }

    final favorites = state.favorites;
    final others = state.others;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CitySectionTitle('Избранные'),
        if (favorites.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text('Нажмите на звёздочку, чтобы добавить город'),
          )
        else
          for (final city in favorites)
            CityTile(
              key: ValueKey(city.id),
              city: city,
              isFavorite: true,
              onTap: () => onCitySelected(city),
              onFavoriteToggled: () => onFavoriteToggled(city.id),
              onDismissed: () => onCityRemoved(city.id),
            ),
        if (others.isNotEmpty) ...[
          const CitySectionTitle('Другие города'),
          for (final city in others)
            CityTile(
              key: ValueKey(city.id),
              city: city,
              isFavorite: false,
              onTap: () => onCitySelected(city),
              onFavoriteToggled: () => onFavoriteToggled(city.id),
              onDismissed: () => onCityRemoved(city.id),
            ),
        ],
      ],
    );
  }
}
