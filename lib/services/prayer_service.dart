import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerResponse {
  final Map<String, String> timings;
  final String hijriEn;
  final String hijriAr;

  PrayerResponse({
    required this.timings,
    required this.hijriEn,
    required this.hijriAr,
  });
}

class PrayerService {
  static Future<PrayerResponse> getPrayerTimes(
    double lat,
    double lng,
  ) async {
    final url = Uri.parse(
      "https://api.aladhan.com/v1/timings"
      "?latitude=$lat&longitude=$lng&method=2",
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Erreur API Athan");
    }

    final data = jsonDecode(response.body);

    final timings =
        Map<String, String>.from(
            data['data']['timings']);

    final hijri = data['data']['date']['hijri'];

    return PrayerResponse(
      timings: timings,
      hijriEn:
          "${hijri['day']} "
          "${hijri['month']['en']} "
          "${hijri['year']}",
      hijriAr:
          "${hijri['day']} "
          "${hijri['month']['ar']} "
          "${hijri['year']}",
    );
  }

  static String cleanTime(String time) {
    return time.split(' ').first;
  }
}
