import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/widgets/app_text_field.dart';
import 'package:health_emergency_giver/core/widgets/blood_type_badge.dart';
import 'package:health_emergency_giver/features/history/application/history_providers.dart';
import 'package:health_emergency_giver/features/home/application/home_providers.dart';
import 'package:health_emergency_giver/features/home/data/donor_self_model.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selfAsync = ref.watch(donorSelfProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: selfAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Impossible de charger le profil.')),
          data: (self) {
            if (self == null) {
              return const Center(child: Text('Profil introuvable.'));
            }
            return _ProfileBody(self: self);
          },
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.self});

  final DonorSelf self;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final structureAsync = ref.watch(structureSummaryProvider(self.structureId));
    final historyAsync = ref.watch(historyListProvider);
    final donationCount = historyAsync.value?.length ?? 0;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                self.nomComplet,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Center(
          child: Column(
            children: [
              BloodTypeBadge(label: self.groupeSanguin, huge: true),
              const SizedBox(height: 4),
              Text('Groupe sanguin', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: kCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Informations personnelles', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Téléphone',
                value: self.telephone,
                onEdit: () => _editField(
                  context,
                  ref,
                  title: 'Modifier le téléphone',
                  label: 'Téléphone',
                  initialValue: self.telephone,
                  onSave: (value) => ref
                      .read(donorSelfRepositoryProvider)
                      .updateProfile(uid: self.id, telephone: value),
                ),
              ),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Localisation',
                value: self.adresse ?? 'Non renseignée',
                onEdit: () => _editField(
                  context,
                  ref,
                  title: 'Modifier l\'adresse',
                  label: 'Adresse',
                  initialValue: self.adresse ?? '',
                  onSave: (value) => ref
                      .read(donorSelfRepositoryProvider)
                      .updateProfile(uid: self.id, adresse: value),
                ),
              ),
              const Divider(height: 24),
              _InfoRow(icon: Icons.cake_outlined, label: 'Âge', value: '${self.age} ans'),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.local_hospital_outlined,
                label: 'Structure de rattachement',
                value: structureAsync.value?.nom ?? '...',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.fieldGap),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: kCardShadow,
          ),
          child: Row(
            children: [
              const Icon(Icons.favorite_rounded, color: AppColors.accent, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$donationCount don${donationCount > 1 ? 's' : ''} au total',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (self.createdAt != null)
                      Text(
                        'Donneur depuis ${self.createdAt!.year}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Center(
          child: TextButton(
            onPressed: () => _showDeleteAccountInfo(context),
            child: const Text('Demander la suppression de mon compte'),
          ),
        ),
      ],
    );
  }

  Future<void> _editField(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String label,
    required String initialValue,
    required Future<void> Function(String value) onSave,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: AppTextField(label: label, controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await onSave(result);
    }
  }

  void _showDeleteAccountInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suppression de compte'),
        content: const Text(
          'Pour supprimer votre compte donneur, contactez directement la '
          'structure de santé qui vous a enregistré·e — elle seule peut '
          'traiter cette demande.',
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onEdit,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
        if (onEdit != null)
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEdit,
          ),
      ],
    );
  }
}
