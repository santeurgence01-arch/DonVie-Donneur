import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/core/providers/current_donor_id_provider.dart';
import 'package:health_emergency_giver/features/history/application/history_providers.dart';
import 'package:health_emergency_giver/features/home/data/donor_self_model.dart';
import 'package:health_emergency_giver/features/home/data/donor_self_repository.dart';

final donorSelfRepositoryProvider = Provider<DonorSelfRepository>((ref) {
  return DonorSelfRepository(FirebaseFirestore.instance);
});

final donorSelfProvider = StreamProvider<DonorSelf?>((ref) {
  final donorId = ref.watch(currentDonorIdProvider);
  if (donorId == null) return Stream.value(null);
  return ref.watch(donorSelfRepositoryProvider).watchSelf(donorId);
});

/// Date du prochain don possible (§4.2) : dernier don de type "entrée" +
/// délai réglementaire par défaut ([kDelaiProchainDonJours]). `null` tant
/// que l'historique n'a pas encore été reçu.
final nextDonationDateProvider = Provider<DateTime?>((ref) {
  final history = ref.watch(historyListProvider).value;
  if (history == null) return null;
  final dons = history.where((m) => m.type == MouvementType.entree);
  if (dons.isEmpty) return null;
  final derniereDate = dons
      .map((m) => m.date)
      .whereType<DateTime>()
      .fold<DateTime?>(
        null,
        (latest, d) => latest == null || d.isAfter(latest) ? d : latest,
      );
  if (derniereDate == null) return null;
  return derniereDate.add(const Duration(days: kDelaiProchainDonJours));
});
