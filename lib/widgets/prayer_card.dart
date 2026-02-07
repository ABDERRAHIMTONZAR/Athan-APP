import 'package:flutter/material.dart';

class PrayerCard extends StatelessWidget {
  final String nameEn;
  final String nameAr;
  final String adhan;
  final String iqamah;
  final IconData icon;
  final Color color;

  const PrayerCard({
    super.key,
    required this.nameEn,
    required this.nameAr,
    required this.adhan,
    required this.iqamah,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nameEn,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(nameAr,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const Spacer(),
              const Icon(Icons.notifications_active_outlined),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _timeBox("Adhan", adhan, color),
              const SizedBox(width: 12),
              _timeBox("Iqamah", iqamah, Colors.grey.shade200),
            ],
          ),
        ],
      ),
    );
  }


  Widget _timeBox(String label, String time, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
