import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city_entity.dart';

class CitySearchResultTile extends StatelessWidget {
  const CitySearchResultTile({
    super.key,
    required this.city,
    required this.isAdded,
    required this.onTap,
  });

  final CityEntity city;
  final bool isAdded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(city.name),
      subtitle: city.country.isEmpty ? null : Text(city.country),
      trailing: isAdded
          ? const Icon(Icons.check)
          : Text('${city.temperature.round()}°'),
      enabled: !isAdded,
      onTap: isAdded ? null : onTap,
    );
  }
}
