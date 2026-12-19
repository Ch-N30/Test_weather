class CityDto {
  const CityDto({
    required this.id,
    required this.name,
    required this.country,
    required this.temperature,
  });

  final int id;
  final String name;
  final String country;
  final double temperature;

  factory CityDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final main = json['main'];
    final sys = json['sys'];
    final temp = main is Map ? main['temp'] : null;
    final country = sys is Map ? sys['country'] : null;

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        temp is! num ||
        !temp.isFinite) {
      throw const FormatException('Некорректные данные города');
    }

    return CityDto(
      id: id,
      name: name,
      country: country is String ? country : '',
      temperature: temp.toDouble(),
    );
  }
}
