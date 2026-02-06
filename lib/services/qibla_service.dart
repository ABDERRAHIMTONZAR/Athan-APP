import 'dart:math';
import 'package:geolocator/geolocator.dart';

class QiblaService {
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  static double calculateQiblaBearing(double lat, double lng) {
    final latRad = lat * pi / 180;
    final lngRad = lng * pi / 180;
    final kLat = kaabaLat * pi / 180;
    final kLng = kaabaLng * pi / 180;

    final y = sin(kLng - lngRad);
    final x =
        cos(latRad) * tan(kLat) - sin(latRad) * cos(kLng - lngRad);

    return (atan2(y, x) * 180 / pi + 360) % 360;
  }

  // 📏 DISTANCE KAABA
  static double calculateDistanceKm(double lat, double lng) {
    return Geolocator.distanceBetween(
          lat,
          lng,
          kaabaLat,
          kaabaLng,
        ) /
        1000;
  }
}
