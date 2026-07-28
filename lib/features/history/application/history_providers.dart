import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/core/providers/current_donor_id_provider.dart';
import 'package:health_emergency_giver/features/history/data/historique_don_model.dart';
import 'package:health_emergency_giver/features/history/data/historique_repository.dart';

final historiqueRepositoryProvider = Provider<HistoriqueRepository>((ref) {
  return HistoriqueRepository(FirebaseFirestore.instance);
});

final historyListProvider = StreamProvider<List<HistoriqueDonModel>>((ref) {
  final donorId = ref.watch(currentDonorIdProvider);
  if (donorId == null) return Stream.value(const []);
  return ref.watch(historiqueRepositoryProvider).watchMine(donorId);
});
