import 'package:flutter/material.dart';
import '../models/prayer.dart';
import '../widgets/app_header.dart';
import '../widgets/prayer_card.dart';

class AllPrayersScreen extends StatelessWidget {
  final List<Prayer> prayers;

  const AllPrayersScreen({
    super.key,
    required this.prayers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
     const AppHeader(
    title: "Horaires des Prières",
    subtitle: "Consultez les heures de prière",
    icon: Icons.access_time,
  ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: prayers.length,
              itemBuilder: (context, index) {
                final prayer = prayers[index];

                return PrayerCard(
                  nameEn: prayer.name,
                  nameAr: _arabicName(prayer.name),
                  adhan: prayer.time,
                  iqamah: _addMinutes(prayer.time, 15),
                  icon: _icon(prayer.name),
                  color: _color(prayer.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🔤 Nom arabe
  String _arabicName(String name) {
    switch (name) {
      case "Fajr":
        return "الفجر";
      case "Dhuhr":
        return "الظهر";
      case "Asr":
        return "العصر";
      case "Maghrib":
        return "المغرب";
      case "Isha":
        return "العشاء";
      default:
        return "";
    }
  }

  // 🎨 Couleur
  Color _color(String name) {
    switch (name) {
      case "Fajr":
        return Colors.deepPurple;
      case "Dhuhr":
        return Colors.orange;
      case "Asr":
        return Colors.deepOrange;
      case "Maghrib":
        return Colors.redAccent;
      case "Isha":
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  // 🕌 Icône
  IconData _icon(String name) {
    switch (name) {
      case "Fajr":
        return Icons.wb_twilight;
      case "Dhuhr":
        return Icons.wb_sunny;
      case "Asr":
        return Icons.wb_sunny_outlined;
      case "Maghrib":
        return Icons.nightlight_round;
      case "Isha":
        return Icons.bedtime;
      default:
        return Icons.access_time;
    }
  }

  String _addMinutes(String time, int minutes) {
    final parts = time.split(":");
    final date = DateTime(
      0,
      1,
      1,
      int.parse(parts[0]),
      int.parse(parts[1]),
    ).add(Duration(minutes: minutes));

    return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }
}
