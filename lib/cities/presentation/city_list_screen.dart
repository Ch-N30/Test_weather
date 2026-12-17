import 'package:material_ui/material_ui.dart';

import '../domain/entities/city_entity.dart';
import '../domain/find_cities_use_case.dart';
import 'widgets/city_search_field.dart';

class CityListScreen extends StatefulWidget {
  const CityListScreen({
    super.key,
    required this.findCities,
    required this.onCitySelected,
    this.initialQuery = '',
  });

  final FindCitiesUseCase findCities;
  final void Function(BuildContext, CityEntity) onCitySelected;
  final String initialQuery;

  @override
  State<CityListScreen> createState() => _CityListScreenState();
}

class _CityListScreenState extends State<CityListScreen> {
  final List<CityEntity> _cities = [];
  final Set<int> _favoriteIds = {};

  void _addCity(CityEntity city) {
    if (_cities.any((item) => item.id == city.id)) return;

    setState(() => _cities.add(city));
  }

  void _toggleFavorite(CityEntity city) {
    setState(() {
      if (_favoriteIds.contains(city.id)) {
        _favoriteIds.remove(city.id);
      } else {
        _favoriteIds.add(city.id);
      }
    });
  }

  void _removeCity(CityEntity city) {
    setState(() {
      _cities.removeWhere((item) => item.id == city.id);
      _favoriteIds.remove(city.id);
    });
  }

  void _openWeather(CityEntity city) {
    widget.onCitySelected(context, city);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _cities
        .where((city) => _favoriteIds.contains(city.id))
        .toList();
    final others = _cities
        .where((city) => !_favoriteIds.contains(city.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFEDF4FB),
      appBar: AppBar(title: const Text('Города')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CitySearchField(
              findCities: widget.findCities,
              addedCityIds: _cities.map((city) => city.id).toSet(),
              onSelected: _addCity,
              initialQuery: widget.initialQuery,
            ),
            const SizedBox(height: 24),
            if (_cities.isEmpty)
              const Center(
                child: Text('Найдите город и добавьте его в список'),
              )
            else ...[
              _sectionTitle('Избранные'),
              if (favorites.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('Нажмите на звёздочку, чтобы добавить город'),
                )
              else
                for (final city in favorites) _cityTile(city),
              if (others.isNotEmpty) ...[
                _sectionTitle('Другие города'),
                for (final city in others) _cityTile(city),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _cityTile(CityEntity city) {
    final isFavorite = _favoriteIds.contains(city.id);

    return Dismissible(
      key: ValueKey(city.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeCity(city),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsetsDirectional.only(end: 20),
        alignment: AlignmentDirectional.centerEnd,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: Text(city.name),
          subtitle: city.country.isEmpty ? null : Text(city.country),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${city.temperature.round()}°',
                style: const TextStyle(fontSize: 24),
              ),
              IconButton(
                tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? Colors.amber : null,
                ),
                onPressed: () => _toggleFavorite(city),
              ),
            ],
          ),
          onTap: () => _openWeather(city),
        ),
      ),
    );
  }
}
