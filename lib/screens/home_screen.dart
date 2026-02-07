import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/prayer.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import '../services/prayer_service.dart';

import '../widgets/header_widget.dart';
import '../widgets/next_prayer_card.dart';
import '../widgets/prayer_list.dart';
import '../widgets/quick_actions.dart';
import '../services/adhan_audio_service.dart';

class HomeScreen extends StatefulWidget {
  final void Function(List<Prayer>) onPrayersLoaded;
  final VoidCallback onGoToPrayers;
  final VoidCallback onGoToQibla;

  const HomeScreen({
    super.key,
    required this.onPrayersLoaded,
    required this.onGoToPrayers,
    required this.onGoToQibla,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
DateTime? _lastAdhanPlayed;

  String city = "";
  String hijriEn = "";
  String hijriAr = "";

  List<Prayer> prayers = [];

  // 🔥 Horloge légère (remplace Timer + setState global)
  final ValueNotifier<DateTime> _now =
      ValueNotifier(DateTime.now());
  Timer? _clock;
void checkAdhan(List<Prayer> prayers) {
  final now = DateTime.now();

  for (final p in prayers) {
    final parts = p.time.split(":");
    final prayerTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    if (now.hour == prayerTime.hour &&
        now.minute == prayerTime.minute &&
        now.second == 0) {
      
      if (_lastAdhanPlayed == null ||
          now.difference(_lastAdhanPlayed!).inMinutes >= 1) {
        _lastAdhanPlayed = now;
        AdhanAudioService.play();
        print("CHECK ADHAN: ${p.name} à ${p.time}");

      }
    }
  }
}

 @override
void initState() {
  super.initState();
  loadData();

  // Future.delayed(const Duration(seconds: 2), () {
  //   AdhanAudioService.play();
  // });

  _clock = Timer.periodic(
    const Duration(seconds: 1),
    (_) {
      final now = DateTime.now();
      _now.value = now;
      checkAdhan(prayers);
    },
  );
}
  @override
  void dispose() {
    _clock?.cancel();
    _now.dispose();  
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      final pos =
          await LocationService.getCurrentLocation();

      final cityName =
          await GeocodingService.getCityFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

      final response =
          await PrayerService.getPrayerTimes(
        pos.latitude,
        pos.longitude,
      );

      final allowed = [
        "Fajr",
        "Dhuhr",
        "Asr",
        "Maghrib",
        "Isha"
      ];

      final loadedPrayers = response.timings.entries
          .where((e) => allowed.contains(e.key))
          .map(
            (e) => Prayer(
              name: e.key,
              time: PrayerService.cleanTime(e.value),
            ),
          )
          .toList();
          
final now = DateTime.now();
final testTime =
    "${now.hour.toString().padLeft(2, '0')}:"
    "${(now.minute + 1).toString().padLeft(2, '0')}";

loadedPrayers[0] = Prayer(
  name: loadedPrayers[0].name,
  time: testTime,
);
      if (!mounted) return;

      setState(() {
        city = cityName;
        hijriEn = response.hijriEn;
        hijriAr = response.hijriAr;
        prayers = loadedPrayers;
        isLoading = false;
      });

      widget.onPrayersLoaded(loadedPrayers);
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Prayer? getNextPrayer(DateTime now) {
    if (prayers.isEmpty) return null;

    for (final p in prayers) {
      final parts = p.time.split(":");
      final t = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      if (t.isAfter(now)) return p;
    }
    return prayers.first;
  }

  String remaining(DateTime now, String time) {
    final p = time.split(":");

    DateTime t = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(p[0]),
      int.parse(p[1]),
    );

    if (t.isBefore(now)) {
      t = t.add(const Duration(days: 1));
    }

    final d = t.difference(now);
    return "${d.inHours}h "
        "${d.inMinutes % 60}m "
        "${d.inSeconds % 60}s";
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final gregorian =
        DateFormat('EEEE d MMMM yyyy', 'fr')
            .format(DateTime.now());

    return SingleChildScrollView(
      child: Column(
        children: [
          HeaderWidget(
            city: city,
            gregorianDate: gregorian,
            hijriEn: hijriEn,
            hijriAr: hijriAr,
          ),
          const SizedBox(height: 12),

          // 🔥 SEULE cette partie se rebuild chaque seconde
         ValueListenableBuilder<DateTime>(
  valueListenable: _now,
  builder: (_, now, __) {
    final next = getNextPrayer(now);

    return Column(
      children: [
        NextPrayerCard(
          name: next?.name ?? "",
          time: next?.time ?? "",
          remaining: next == null
              ? ""
              : remaining(now, next.time),
        ),
        const SizedBox(height: 12),
        PrayerList(
          prayers: prayers,
          nextPrayer: next,
          now: now,
        ),
      ],
    );
  },
),
          const SizedBox(height: 12),
          QuickActions(
            onGoToPrayers: widget.onGoToPrayers,
            onGoToQibla: widget.onGoToQibla,
          ),
        ],
      ),
    );
  }
}
