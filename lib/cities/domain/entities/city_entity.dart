class CityEntity {
  const CityEntity({
    required this.id,
    required this.name,
    required this.country,
    required this.temperature,
    this.isCached = false,
  });

  final int id;
  final String name;
  final String country;
  final double temperature;
  final bool isCached;

  CityEntity withTemperature(double value, {bool isCached = false}) {
    return CityEntity(
      id: id,
      name: name,
      country: country,
      temperature: value,
      isCached: isCached,
    );
  }
}
