import 'package:flutter/material.dart';
import '/core/theme/space_theme.dart';

class ExploreCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ExploreCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: SpaceTheme.cardBackground,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: SpaceTheme.spaceBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: SpaceTheme.accentBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(color: SpaceTheme.textSecondary)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: SpaceTheme.textSecondary),
        onTap: onTap,
      ),
    );
  }
}