import 'package:flutter/material.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';

/// Statut de réponse d'une notification — §4.3.1 : "En attente de votre
/// réponse" (orange, horloge), "Vous avez confirmé" (vert, check),
/// "Vous avez décliné" (gris, croix discrète).
class ReponseStatusChip extends StatelessWidget {
  const ReponseStatusChip({super.key, required this.statut});

  final ReponseStatut statut;

  (Color color, IconData icon, String label) get _style => switch (statut) {
    ReponseStatut.enAttente => (
      AppColors.alert,
      Icons.schedule_rounded,
      'En attente de votre réponse',
    ),
    ReponseStatut.confirme => (
      AppColors.success,
      Icons.check_circle_rounded,
      'Vous avez confirmé',
    ),
    ReponseStatut.decline => (
      AppColors.textSecondary,
      Icons.cancel_outlined,
      'Vous avez décliné',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = _style;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }
}
