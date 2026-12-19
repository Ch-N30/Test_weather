import '../entities/city_entity.dart';

class CitySearchState {
  const CitySearchState({
    required this.query,
    this.byLocation = false,
    this.isLoading = false,
    this.results = const [],
    this.error,
  });

  final String query;
  final bool byLocation;
  final bool isLoading;
  final List<CityEntity> results;
  final String? error;
}
