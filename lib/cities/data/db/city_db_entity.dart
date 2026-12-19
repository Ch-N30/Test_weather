class CityDbEntity {
  const CityDbEntity({
    required this.id,
    required this.name,
    required this.country,
    required this.temperature,
    required this.isFavorite,
  });

  final int id;
  final String name;
  final String country;
  final double temperature;
  final bool isFavorite;

  factory CityDbEntity.fromJson(Object? json) {
    if (json case {
      'id': int id,
      'name': String name,
      'country': String country,
      'temperature': num temperature,
      'isFavorite': bool isFavorite,
    }) {
      if (id > 0 && name.trim().isNotEmpty && temperature.isFinite) {
        return CityDbEntity(
          id: id,
          name: name,
          country: country,
          temperature: temperature.toDouble(),
          isFavorite: isFavorite,
        );
      }
    }
    throw const FormatException('Некорректная запись города');
  }

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'country': country,
    'temperature': temperature,
    'isFavorite': isFavorite,
  };
}
