import 'package:flutter/material.dart';
import '../models/prayer.dart';

/// ✅ Vérifie si l'heure est valide (HH:mm)
bool isValidTime(String time) {
  return RegExp(r'^\d{2}:\d{2}$').hasMatch(time);
}

/// 🧭 Détermine le statut de la prière
String getPrayerStatus(
  Prayer prayer,
  Prayer? nextPrayer,
  DateTime now,
) {
  // ⛔ heure pas encore chargée
  if (!isValidTime(prayer.time)) {
    return "upcoming";
  }

  // 🔒 sécurité null
  if (nextPrayer != null && prayer.name == nextPrayer.name) {
    return "next";
  }

  final parts = prayer.time.split(":");
  final prayerTime = DateTime(
    now.year,
    now.month,
    now.day,
    int.parse(parts[0]),
    int.parse(parts[1]),
  );

  if (prayerTime.isBefore(now)) return "completed";
  return "upcoming";
}

/// 🏷️ Widget de statut
Widget statusWidget(String status) {
  switch (status) {
    case "next":
      return const Text(
        "La prochaine prière",
        style: TextStyle(
          color: Colors.teal,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
    case "completed":
      return const Text(
        "Terminée",
        style: TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      );
    default:
      return const SizedBox();
  }
}

/// 🎨 Icône selon la prière
IconData getPrayerIcon(String name) {
  switch (name) {
    case "Fajr":
      return Icons.wb_twilight;
    case "Dhuhr":
      return Icons.wb_sunny;
    case "Asr":
      return Icons.wb_sunny_outlined;
    case "Maghrib":
      return Icons.wb_twilight_outlined;
    case "Isha":
      return Icons.nights_stay;
    default:
      return Icons.access_time;
  }
}

/// 🎨 Couleur selon la prière
Color getPrayerColor(String name) {
  switch (name) {
    case "Fajr":
      return Colors.deepPurple;
    case "Dhuhr":
      return Colors.orange;
    case "Asr":
      return Colors.deepOrange;
    case "Maghrib":
      return Colors.pink;
    case "Isha":
      return Colors.indigo;
    default:
      return Colors.grey;
  }
}

/// 🕌 Icône UI
Widget prayerIcon(String name) {
  return Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: getPrayerColor(name),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(
      getPrayerIcon(name),
      color: Colors.white,
      size: 22,
    ),
  );
}

/// 📋 Liste des prières
class PrayerList extends StatelessWidget {
  final List<Prayer> prayers;
  final Prayer? nextPrayer; // ✅ nullable
  final DateTime now;       // ✅ temps injecté
  final bool isScrollable;

  const PrayerList({
    super.key,
    required this.prayers,
    required this.now,
    required this.nextPrayer,
    this.isScrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: isScrollable
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: prayers.length,
      itemBuilder: (context, index) {
        final prayer = prayers[index];
        final status =
            getPrayerStatus(prayer, nextPrayer, now);
        final isNext = status == "next";

        return Container(
          margin: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: isNext
                ? Border.all(color: Colors.teal, width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            leading: prayerIcon(prayer.name),

            title: Text(
              prayer.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            subtitle: statusWidget(status),

            trailing: Text(
              prayer.time,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isNext
                    ? Colors.teal
                    : Colors.grey[700],
              ),
            ),
          ),
        );
      },
    );
  }
}
