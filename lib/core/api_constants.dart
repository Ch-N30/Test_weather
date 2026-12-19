abstract final class ApiConstants {
  static const baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');

  static const weather = '/weather';
  static const forecast = '/forecast';
  static const find = '/find';
  static String iconUrl(String code) =>
      'https://openweathermap.org/img/wn/$code@4x.png';

  static const units = 'metric';
  static const language = 'ru';
}
