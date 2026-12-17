import 'package:material_ui/material_ui.dart';

import '../../domain/bloc/city_search_state.dart';
import '../../domain/entities/city_entity.dart';
import 'city_search_result_tile.dart';

class CitySearchSuggestions extends StatelessWidget {
  const CitySearchSuggestions({
    super.key,
    required this.search,
    required this.addedCityIds,
    required this.onSelected,
  });

  final CitySearchState search;
  final Set<int> addedCityIds;
  final ValueChanged<CityEntity> onSelected;

  @override
  Widget build(BuildContext context) {
    final String? message;
    if (search.query.length < 2) {
      message = 'Введите минимум 2 символа';
    } else if (search.isLoading) {
      message = null;
    } else if (search.error != null) {
      message = search.error;
    } else if (search.results.isEmpty) {
      message = 'Города не найдены';
    } else {
      message = null;
    }

    return Card(
      margin: const EdgeInsets.only(top: 4),
      clipBehavior: Clip.antiAlias,
      child: message != null
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text(message)),
            )
          : search.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    primary: false,
                    shrinkWrap: true,
                    itemCount: search.results.length,
                    itemBuilder: (context, index) {
                      final city = search.results[index];

                      return CitySearchResultTile(
                        city: city,
                        isAdded: addedCityIds.contains(city.id),
                        onTap: () => onSelected(city),
                      );
                    },
                  ),
                ),
    );
  }
}
