import 'package:flutter/material.dart';

class HeaderWidget extends StatelessWidget {
  final String city;
  final String gregorianDate;
  final String hijriEn;
  final String hijriAr;

  const HeaderWidget({
    super.key,
    required this.city,
    required this.gregorianDate,
    required this.hijriEn,
    required this.hijriAr,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                city,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(gregorianDate,
              style: const TextStyle(color: Colors.white)),
          Text(hijriEn,
              style: const TextStyle(color: Colors.white70)),
          Text(
            hijriAr,
            textDirection: TextDirection.rtl,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
