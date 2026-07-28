import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/utils/relative_time.dart';
import 'package:health_emergency_giver/core/widgets/blood_type_badge.dart';
import 'package:health_emergency_giver/core/widgets/empty_state_view.dart';
import 'package:health_emergency_giver/core/widgets/skeleton_loader.dart';
import 'package:health_emergency_giver/core/widgets/urgency_badge.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';
import 'package:health_emergency_giver/features/notifications/data/reponse_model.dart';
import 'package:health_emergency_giver/features/notifications/presentation/widgets/reponse_status_chip.dart';

class NotificationsListScreen extends ConsumerWidget {
  const NotificationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reponsesAsync = ref.watch(reponsesListProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Expanded(
                child: reponsesAsync.when(
                  loading: () => const SkeletonList(count: 4),
                  error: (_, _) => const Center(
                    child: Text('Impossible de charger vos notifications.'),
                  ),
                  data: (reponses) {
                    if (reponses.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.notifications_none_rounded,
                        title: 'Aucune demande pour le moment',
                        message:
                            'Merci de faire partie de notre réseau de '
                            'donneurs !',
                      );
                    }
                    return ListView.separated(
                      itemCount: reponses.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _NotificationCard(reponse: reponses[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({required this.reponse});

  final ReponseModel reponse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demandeAsync = ref.watch(demandeSummaryProvider(reponse.demandeId));
    final structureAsync = ref.watch(
      structureSummaryProvider(reponse.structureId),
    );
    final isPending = !reponse.isAnswered;

    return Opacity(
      opacity: isPending ? 1 : 0.8,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () => context.push('/notifications/${reponse.id}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: isPending
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
            boxShadow: kCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  demandeAsync.maybeWhen(
                    data: (demande) => demande != null
                        ? UrgencyBadge(level: demande.niveauUrgence)
                        : const SizedBox.shrink(),
                    orElse: () => const SizedBox.shrink(),
                  ),
                  const Spacer(),
                  if (reponse.notifiedAt != null)
                    Text(
                      formatRelativeTime(reponse.notifiedAt!),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                structureAsync.value?.nom ?? '...',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              if (reponse.distanceKm > 0)
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${reponse.distanceKm.toStringAsFixed(1)} km',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 12),
              ReponseStatusChip(statut: reponse.statut),
            ],
          ),
        ),
      ),
    );
  }
}
