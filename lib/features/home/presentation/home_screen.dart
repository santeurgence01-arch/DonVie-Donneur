import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/core/widgets/blood_type_badge.dart';
import 'package:health_emergency_giver/core/widgets/skeleton_loader.dart';
import 'package:health_emergency_giver/features/history/application/history_providers.dart';
import 'package:health_emergency_giver/features/home/application/home_providers.dart';
import 'package:health_emergency_giver/features/home/data/donor_self_model.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('d MMMM yyyy', 'fr_FR');

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selfAsync = ref.watch(donorSelfProvider);

    return Scaffold(
      body: SafeArea(
        child: selfAsync.when(
          loading: () => const _LoadingBody(),
          error: (_, _) => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('Impossible de charger votre profil.'),
            ),
          ),
          data: (self) {
            if (self == null) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Profil introuvable.'),
                ),
              );
            }
            return _HomeBody(self: self);
          },
        ),
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: const [
        SkeletonBox(width: 180, height: 26),
        SizedBox(height: 24),
        SkeletonBox(height: 160, borderRadius: AppRadius.card),
        SizedBox(height: 16),
        SkeletonBox(height: 90, borderRadius: AppRadius.card),
        SizedBox(height: 16),
        SkeletonBox(height: 90, borderRadius: AppRadius.card),
      ],
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.self});

  final DonorSelf self;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingCount = ref.watch(pendingNotificationsCountProvider);
    final nextDonationDate = ref.watch(nextDonationDateProvider);
    final historyAsync = ref.watch(historyListProvider);
    final donationCount =
        historyAsync.value
            ?.where((m) => m.type == MouvementType.entree)
            .length ??
        0;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Text(
          'Bonjour, ${self.nomComplet.split(' ').first} 👋',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (pendingCount > 0) ...[
          const SizedBox(height: AppSpacing.fieldGap),
          _PendingBanner(count: pendingCount),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        _BloodTypeCard(groupeSanguin: self.groupeSanguin),
        const SizedBox(height: AppSpacing.fieldGap),
        _AvailabilityCard(self: self),
        const SizedBox(height: AppSpacing.fieldGap),
        _StatsCard(donationCount: donationCount),
        const SizedBox(height: AppSpacing.fieldGap),
        _NextDonationCard(
          nextDonationDate: nextDonationDate,
          hasHistory: historyAsync.value?.isNotEmpty ?? false,
        ),
      ],
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: () => context.go('/notifications'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dangerBg,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            const Icon(Icons.campaign_rounded, color: AppColors.danger),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                count == 1
                    ? 'Une structure a besoin de votre groupe sanguin !'
                    : 'Vous avez $count demandes en attente.',
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.danger),
          ],
        ),
      ),
    );
  }
}

class _BloodTypeCard extends StatelessWidget {
  const _BloodTypeCard({required this.groupeSanguin});

  final String groupeSanguin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryLight, AppColors.surface],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: kCardShadow,
      ),
      child: Column(
        children: [
          BloodTypeBadge(label: groupeSanguin, huge: true),
          const SizedBox(height: 8),
          Text('Votre groupe sanguin', style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends ConsumerWidget {
  const _AvailabilityCard({required this.self});

  final DonorSelf self;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: kCardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Je suis disponible pour donner',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Switch(
            value: self.disponible,
            onChanged: (value) {
              ref
                  .read(donorSelfRepositoryProvider)
                  .setDisponible(self.id, value);
            },
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.donationCount});

  final int donationCount;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: Text(
              donationCount == 0
                  ? "Vous n'avez pas encore effectué de don, merci de faire "
                        "partie de notre réseau !"
                  : 'Vous avez déjà donné $donationCount fois. Merci, vous '
                        'faites une réelle différence 💙',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextDonationCard extends StatelessWidget {
  const _NextDonationCard({
    required this.nextDonationDate,
    required this.hasHistory,
  });

  final DateTime? nextDonationDate;
  final bool hasHistory;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isAvailableNow =
        !hasHistory || nextDonationDate == null || !nextDonationDate!.isAfter(now);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAvailableNow ? AppColors.successBg : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: isAvailableNow ? null : kCardShadow,
      ),
      child: Row(
        children: [
          Icon(
            Icons.event_available_rounded,
            color: isAvailableNow ? AppColors.success : AppColors.textSecondary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              isAvailableNow
                  ? 'Vous êtes disponible pour un nouveau don dès maintenant !'
                  : 'Vous pourrez donner à nouveau à partir du '
                        '${_dateFormat.format(nextDonationDate!)}.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isAvailableNow ? AppColors.success : null,
                fontWeight: isAvailableNow ? FontWeight.w600 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
