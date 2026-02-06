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

class HomeScreen extends StatefulWidget {
final void Function(List<Prayer>) onPrayersLoaded;
  final VoidCallback onGoToPrayers;
const HomeScreen({
  super.key,
  required this.onPrayersLoaded,
  required this.onGoToPrayers,
});


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;

  String city = "";
  String hijriEn = "";
  String hijriAr = "";

  List<Prayer> prayers = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    loadData();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadData() async {
  try {
    final pos = await LocationService.getCurrentLocation();

    final cityName =
        await GeocodingService.getCityFromCoordinates(
      pos.latitude,
      pos.longitude,
    );

    final response = await PrayerService.getPrayerTimes(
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

  Prayer getNextPrayer() {
    final now = DateTime.now();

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

  String remaining(String time) {
    final now = DateTime.now();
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
    return "${d.inHours}h ${d.inMinutes % 60}m ${d.inSeconds % 60}s";
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final next = getNextPrayer();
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
          NextPrayerCard(
            name: next.name,
            time: next.time,
            remaining: remaining(next.time),
          ),
          const SizedBox(height: 12),
          PrayerList(
            prayers: prayers,
            nextPrayer: next,
          ),
          const SizedBox(height: 12),
          QuickActions(
            onGoToPrayers: widget.onGoToPrayers,
          ),
        ],
      ),
    );
  }
}
