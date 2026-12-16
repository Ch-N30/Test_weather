import 'package:material_ui/material_ui.dart';

class CityListScreen extends StatefulWidget {
  const CityListScreen({super.key, required this.selectedCity});

  final String selectedCity;

  @override
  State<CityListScreen> createState() => _CityListScreenState();
}

class _CityListScreenState extends State<CityListScreen> {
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

  String _query = '';

  void _selectCity(String city) {
    final value = city.trim();
    if (value.isEmpty) return;

    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final cities = [..._cities];
    final selected = widget.selectedCity;
    if (selected.isNotEmpty &&
        !cities.any((city) => city.toLowerCase() == selected.toLowerCase())) {
      cities.insert(0, selected);
    }

    final query = _query.trim().toLowerCase();
    final filteredCities = cities
        .where((city) => city.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFEDF4FB),
      appBar: AppBar(
        title: const Text('Выбор города'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: _selectCity,
                decoration: const InputDecoration(
                  hintText: 'Введите название города',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filteredCities.length,
                itemBuilder: (context, index) {
                  final city = filteredCities[index];
                  final isSelected =
                      city.toLowerCase() == selected.toLowerCase();

                  return ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(city),
                    selected: isSelected,
                    trailing: isSelected ? const Icon(Icons.check) : null,
                    onTap: () => _selectCity(city),
                  );
                },
              ),
            ),
            if (query.isNotEmpty &&
                !cities.any((city) => city.toLowerCase() == query))
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => _selectCity(_query),
                  child: Text('Выбрать «${_query.trim()}»'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
