import 'package:material_ui/material_ui.dart';

class CityListScreen extends StatelessWidget {
  const CityListScreen({super.key, required this.selectedCity});

  final String selectedCity;

  static const _cities = [
    'Moscow',
    'Saint Petersburg',
    'Krasnodar',
    'Kazan',
    'Sochi',
    'Yekaterinburg',
    'Novosibirsk',
    'Rostov-on-Don',
    'Nizhny Novgorod',
    'Vladivostok',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDF4FB),
      appBar: AppBar(
        title: const Text('Выбор города'),
      ),
      body: SafeArea(
        child: ListView.builder(
          itemCount: _cities.length,
          itemBuilder: (context, index) {
            final city = _cities[index];
            final isSelected =
                city.toLowerCase() == selectedCity.toLowerCase();

            return ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(city),
              selected: isSelected,
              trailing: isSelected ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, city),
            );
          },
        ),
      ),
    );
  }
}
