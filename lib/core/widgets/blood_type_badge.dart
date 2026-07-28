import 'package:flutter/material.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';

/// Badge pilule affichant un groupe sanguin (fond `#F9DEDC`, texte
/// `#B3261E` bold) — §3.3. [huge] sert au très grand format de l'écran
/// d'accueil / profil (§4.2, §4.4).
class BloodTypeBadge extends StatelessWidget {
  const BloodTypeBadge({super.key, required this.label, this.huge = false});

  final String label;
  final bool huge;

  @override
  Widget build(BuildContext context) {
    if (huge) {
      return Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: 48,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    );
  }
}
