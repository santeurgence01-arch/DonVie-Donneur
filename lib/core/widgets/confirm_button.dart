import 'package:flutter/material.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';

/// Bouton vert "Je confirme ma disponibilité" — §4.3.2. Distinct de
/// [PrimaryButton] (rouge, réservé aux actions de marque comme la
/// connexion) : le vert signale ici spécifiquement une confirmation de
/// disponibilité.
class ConfirmButton extends StatelessWidget {
  const ConfirmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text(label),
            ],
          );

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.success,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        disabledForegroundColor: AppColors.textDisabled,
        minimumSize: const Size.fromHeight(kMinButtonHeight),
      ),
      child: child,
    );
  }
}
