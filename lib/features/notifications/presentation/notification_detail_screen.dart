import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/widgets/blood_type_badge.dart';
import 'package:health_emergency_giver/core/widgets/confirm_button.dart';
import 'package:health_emergency_giver/core/widgets/secondary_button.dart';
import 'package:health_emergency_giver/core/widgets/urgency_badge.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';
import 'package:health_emergency_giver/features/notifications/data/reponse_model.dart';
import 'package:health_emergency_giver/features/notifications/presentation/widgets/reponse_status_chip.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

final _dateTimeFormat = DateFormat('d MMMM yyyy à HH:mm', 'fr_FR');

class NotificationDetailScreen extends ConsumerStatefulWidget {
  const NotificationDetailScreen({super.key, required this.reponseId});

  final String reponseId;

  @override
  ConsumerState<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState
    extends ConsumerState<NotificationDetailScreen> {
  bool _forceShowButtons = false;

  Future<void> _confirm(ReponseModel reponse, String structureNom) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer votre disponibilité'),
        content: Text(
          'Merci de confirmer votre venue à $structureNom dès que possible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await ref
        .read(respondControllerProvider.notifier)
        .respond(reponse.id, ReponseStatut.confirme);
    if (ok && mounted) setState(() => _forceShowButtons = false);
  }

  Future<void> _decline(ReponseModel reponse) async {
    final ok = await ref
        .read(respondControllerProvider.notifier)
        .respond(reponse.id, ReponseStatut.decline);
    if (ok && mounted) {
      setState(() => _forceShowButtons = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Merci de nous avoir informés.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reponseAsync = ref.watch(reponseDetailProvider(widget.reponseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la demande')),
      body: SafeArea(
        child: reponseAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Impossible de charger la demande.')),
          data: (reponse) {
            if (reponse == null) {
              return const Center(child: Text('Cette demande est introuvable.'));
            }
            return _DetailBody(
              reponse: reponse,
              showButtons: _forceShowButtons || !reponse.isAnswered,
              onConfirm: (structureNom) => _confirm(reponse, structureNom),
              onDecline: () => _decline(reponse),
              onEditResponse: () => setState(() => _forceShowButtons = true),
            );
          },
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({
    required this.reponse,
    required this.showButtons,
    required this.onConfirm,
    required this.onDecline,
    required this.onEditResponse,
  });

  final ReponseModel reponse;
  final bool showButtons;
  final void Function(String structureNom) onConfirm;
  final VoidCallback onDecline;
  final VoidCallback onEditResponse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demandeAsync = ref.watch(demandeSummaryProvider(reponse.demandeId));
    final structureAsync = ref.watch(
      structureSummaryProvider(reponse.structureId),
    );
    final respondState = ref.watch(respondControllerProvider);
    final structureNom = structureAsync.value?.nom ?? 'la structure';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Center(
          child: demandeAsync.maybeWhen(
            data: (demande) => demande != null
                ? UrgencyBadge(level: demande.niveauUrgence, large: true)
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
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
              Text(structureNom, style: Theme.of(context).textTheme.titleLarge),
              if (structureAsync.value?.adresse != null) ...[
                const SizedBox(height: 6),
                Text(
                  structureAsync.value!.adresse!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              if (reponse.distanceKm > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${reponse.distanceKm.toStringAsFixed(1)} km de chez vous',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: demandeAsync.maybeWhen(
                  data: (demande) =>
                      demande?.groupesSanguins
                          .map((g) => BloodTypeBadge(label: g))
                          .toList() ??
                      const [],
                  orElse: () => const [],
                ),
              ),
              if (reponse.notifiedAt != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Reçue le ${_dateTimeFormat.format(reponse.notifiedAt!)}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ],
          ),
        ),
        if (structureAsync.value?.localisation != null) ...[
          const SizedBox(height: AppSpacing.fieldGap),
          SecondaryButton(
            label: "Voir l'itinéraire",
            onPressed: () {
              final loc = structureAsync.value!.localisation!;
              final uri = Uri.parse(
                'https://www.google.com/maps/search/?api=1&query='
                '${loc.latitude},${loc.longitude}',
              );
              launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        if (showButtons) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Êtes-vous disponible pour ce don ?',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                ConfirmButton(
                  label: 'Je confirme ma disponibilité',
                  isLoading: respondState.isLoading,
                  onPressed: () => onConfirm(structureNom),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Je décline cette fois',
                  onPressed: respondState.isLoading ? null : onDecline,
                ),
              ],
            ),
          ),
        ] else ...[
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
                ReponseStatusChip(statut: reponse.statut),
                if (reponse.respondedAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'le ${_dateTimeFormat.format(reponse.respondedAt!)}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onEditResponse,
                  child: const Text('Modifier ma réponse'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
