import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/location_failure.dart';

class LocationService {
  const LocationService({this._platform});

  final GeolocatorPlatform? _platform;

  Future<({double latitude, double longitude})> current() async {
    final platform = _platform ?? GeolocatorPlatform.instance;
    try {
      if (!await platform.isLocationServiceEnabled()) {
        throw LocationFailure.disabled;
      }
      var permission = await platform.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await platform.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw LocationFailure.deniedForever;
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw LocationFailure.denied;
      }

      final point = await platform.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 25),
        ),
      );
      return (latitude: point.latitude, longitude: point.longitude);
    } on LocationFailure {
      rethrow;
    } on LocationServiceDisabledException {
      throw LocationFailure.disabled;
    } on PermissionDeniedException {
      throw LocationFailure.denied;
    } on TimeoutException {
      throw LocationFailure.timeout;
    } catch (_) {
      throw LocationFailure.unavailable;
    }
  }
}
