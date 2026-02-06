import 'package:flutter/material.dart';

class NextPrayerCard extends StatelessWidget {
  final String name;
  final String time;
  final String remaining;

  const NextPrayerCard({
    super.key,
    required this.name,
    required this.time,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: const Icon(Icons.access_time, color: Colors.teal),
        title: Text(name),
        subtitle: const Text("La prochaine prière"),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              time,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal),
            ),
            Text("in $remaining"),
          ],
        ),
      ),
    );
  }
}
