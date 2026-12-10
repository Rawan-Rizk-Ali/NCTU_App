import 'package:geolocator/geolocator.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

class LocationService {
  const LocationService();

  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const PermissionException(
        message: 'Location is turned off. Please turn it on and try again.',
        code: 'location-service-disabled',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const PermissionException(
        message: 'Location permission was denied.',
        code: 'location-permission-denied',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const PermissionException(
        message:
            'Location permission is permanently denied. Enable it from the app settings.',
        code: 'location-permission-denied-forever',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    if (position.isMocked) {
      throw const PermissionException(
        message: 'Mock locations are not allowed.',
        code: 'mock-location',
      );
    }

    return position;
  }

  double distanceInMeters({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) {
    return Geolocator.distanceBetween(
      fromLatitude,
      fromLongitude,
      toLatitude,
      toLongitude,
    );
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();
}