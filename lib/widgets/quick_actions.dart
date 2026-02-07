import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onGoToPrayers;
  final VoidCallback onGoToQibla;

  const QuickActions({
    super.key,
    required this.onGoToPrayers,
    required this.onGoToQibla,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ActionCard(
              icon: Icons.explore,
              label: "Trouver la Qibla",
              onTap: onGoToQibla,
              isPrimary: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ActionCard(
              icon: Icons.access_time,
              label: "Horaires de prière",
              onTap: onGoToPrayers,
            ),
          ),
        ],
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const ActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: 
               theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.teal,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyMedium?.color ?? Colors.black87,

              ),
            ),
          ],
        ),
      ),
    );
  }
}
