import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/widgets/blood_type_badge.dart';
import 'package:health_emergency_giver/core/widgets/empty_state_view.dart';
import 'package:health_emergency_giver/core/widgets/skeleton_loader.dart';
import 'package:health_emergency_giver/features/history/application/history_providers.dart';
import 'package:health_emergency_giver/features/history/data/historique_don_model.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('d MMMM yyyy', 'fr_FR');

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyListProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mon historique de dons',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Expanded(
                child: historyAsync.when(
                  loading: () => const SkeletonList(count: 4),
                  error: (_, _) => const Center(
                    child: Text("Impossible de charger l'historique."),
                  ),
                  data: (dons) {
                    if (dons.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.timeline_rounded,
                        title: 'Aucun don enregistré pour le moment',
                        message:
                            'Votre premier don marquera le début de votre '
                            "historique. Merci de vous être inscrit·e "
                            'comme donneur !',
                      );
                    }
                    return ListView.builder(
                      itemCount: dons.length,
                      itemBuilder: (context, index) => _TimelineRow(
                        don: dons[index],
                        isLast: index == dons.length - 1,
                      ),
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

class _TimelineRow extends ConsumerWidget {
  const _TimelineRow({required this.don, required this.isLast});

  final HistoriqueDonModel don;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final structureAsync = ref.watch(structureSummaryProvider(don.structureId));

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: AppColors.border),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    don.date != null ? _dateFormat.format(don.date!) : '—',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    structureAsync.value?.nom ?? '...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  BloodTypeBadge(label: don.groupeSanguin),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
