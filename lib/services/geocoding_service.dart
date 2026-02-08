import 'package:geocoding/geocoding.dart';

class GeocodingService {
  static Future<String> getCityFromCoordinates(
      double lat, double lng) async {
    final placemarks =
        
        await placemarkFromCoordinates(lat, lng);

    if (placemarks.isEmpty) {
      return "Ville inconnue";
    }

    final place = placemarks.first;
    return "${place.locality}, ${place.country}";
  }
}
