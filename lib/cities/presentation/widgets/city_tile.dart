import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city_entity.dart';

class CityTile extends StatelessWidget {
  const CityTile({
    super.key,
    required this.city,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggled,
    required this.onDismissed,
  });

  final CityEntity city;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggled;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(city.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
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
                onPressed: onFavoriteToggled,
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
