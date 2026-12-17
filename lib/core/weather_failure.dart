enum WeatherFailure implements Exception {
  cityNotFound,
  invalidApiKey,
  requestLimit,
  connection,
  invalidData,
  unavailable,
}
