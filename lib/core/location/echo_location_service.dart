import 'package:geolocator/geolocator.dart';

class CaptureLocation {
  const CaptureLocation({
    required this.latitude,
    required this.longitude,
    this.locationName,
  });

  final double latitude;
  final double longitude;
  final String? locationName;
}

/// Best-effort GPS for tagging captures. Never blocks posting if unavailable.
abstract final class EchoLocationService {
  static Future<CaptureLocation?> current() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return CaptureLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        locationName: _labelFromCoordinates(position.latitude, position.longitude),
      );
    } catch (_) {
      return null;
    }
  }

  static String? _labelFromCoordinates(double lat, double lng) {
    // Lightweight label until reverse-geocoding is added.
    final latDir = lat >= 0 ? 'N' : 'S';
    final lngDir = lng >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(2)}°$latDir, ${lng.abs().toStringAsFixed(2)}°$lngDir';
  }
}
