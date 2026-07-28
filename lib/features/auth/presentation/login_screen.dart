import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/widgets/app_text_field.dart';
import 'package:health_emergency_giver/core/widgets/donor_id_input_formatter.dart';
import 'package:health_emergency_giver/core/widgets/primary_button.dart';
import 'package:health_emergency_giver/features/auth/application/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(loginControllerProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(loginControllerProvider.notifier)
        .signIn(_idController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.sectionGap,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const _LogoHeader(),
                    const SizedBox(height: AppSpacing.sectionGap),
                    Text(
                      'Bienvenue',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Connectez-vous avec votre identifiant donneur',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    AppTextField(
                      label: 'Identifiant donneur',
                      controller: _idController,
                      keyboardType: TextInputType.visiblePassword,
                      semanticsLabel: 'Identifiant donneur',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 20,
                        letterSpacing: 1,
                      ),
                      inputFormatters: [DonorIdInputFormatter()],
                      validator: (value) {
                        if (value == null || value.trim().length < 19) {
                          return 'Identifiant incomplet.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Cet identifiant vous a été remis par votre structure "
                      "de santé lors de votre inscription.",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.fieldGap),
                    if (loginState.errorType != null) ...[
                      _LoginErrorBanner(errorType: loginState.errorType!),
                      const SizedBox(height: AppSpacing.fieldGap),
                    ],
                    PrimaryButton(
                      label: 'Se connecter',
                      isLoading: loginState.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => _showHelpDialog(context),
                        child: const Text("Besoin d'aide ?"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Besoin d'aide ?"),
        content: const Text(
          "Votre identifiant vous a été remis en main propre par la "
          "structure de santé où vous vous êtes inscrit·e comme donneur. "
          "Si vous l'avez perdu, contactez directement cette structure "
          "pour le récupérer.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class _LogoHeader extends StatelessWidget {
  const _LogoHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.favorite_rounded,
            color: AppColors.primary,
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'DonVie',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _LoginErrorBanner extends StatelessWidget {
  const _LoginErrorBanner({required this.errorType});

  final LoginErrorType errorType;

  @override
  Widget build(BuildContext context) {
    final message = switch (errorType) {
      LoginErrorType.notFound =>
        'Identifiant introuvable. Vérifiez la saisie ou contactez votre '
            'structure de santé.',
      LoginErrorType.disabled =>
        'Votre compte est actuellement inactif. Contactez votre structure '
            'de santé pour plus d\'informations.',
      LoginErrorType.network =>
        'Impossible de se connecter. Vérifiez votre connexion internet.',
      LoginErrorType.unknown => 'Une erreur est survenue. Réessayez.',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dangerBg,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
