import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/core/providers/current_donor_id_provider.dart';
import 'package:health_emergency_giver/features/notifications/data/demande_summary_repository.dart';
import 'package:health_emergency_giver/features/notifications/data/reponse_model.dart';
import 'package:health_emergency_giver/features/notifications/data/reponse_repository.dart';
import 'package:health_emergency_giver/features/notifications/data/structure_summary_repository.dart';

final reponseRepositoryProvider = Provider<ReponseRepository>((ref) {
  return ReponseRepository(FirebaseFirestore.instance);
});

final structureSummaryRepositoryProvider =
    Provider<StructureSummaryRepository>((ref) {
      return StructureSummaryRepository(FirebaseFirestore.instance);
    });

final demandeSummaryRepositoryProvider = Provider<DemandeSummaryRepository>((
  ref,
) {
  return DemandeSummaryRepository(FirebaseFirestore.instance);
});

final reponsesListProvider = StreamProvider<List<ReponseModel>>((ref) {
  final donorId = ref.watch(currentDonorIdProvider);
  if (donorId == null) return Stream.value(const []);
  return ref.watch(reponseRepositoryProvider).watchMine(donorId);
});

/// Nombre de notifications en attente de réponse — utilisé pour le badge
/// de l'onglet Notifications (§3.4) et la bannière d'accueil (§4.2).
final pendingNotificationsCountProvider = Provider<int>((ref) {
  final reponses = ref.watch(reponsesListProvider).value ?? const [];
  return reponses.where((r) => !r.isAnswered).length;
});

final reponseDetailProvider = StreamProvider.family<ReponseModel?, String>((
  ref,
  reponseId,
) {
  return ref.watch(reponseRepositoryProvider).watchOne(reponseId);
});

final structureSummaryProvider = StreamProvider.family((
  ref,
  String structureId,
) {
  return ref.watch(structureSummaryRepositoryProvider).watchOne(structureId);
});

final demandeSummaryProvider = StreamProvider.family((
  ref,
  String demandeId,
) {
  return ref.watch(demandeSummaryRepositoryProvider).watchOne(demandeId);
});

class RespondState {
  const RespondState({this.isLoading = false, this.hasError = false});

  final bool isLoading;
  final bool hasError;
}

final respondControllerProvider =
    StateNotifierProvider.autoDispose<RespondController, RespondState>((ref) {
      return RespondController(ref.watch(reponseRepositoryProvider));
    });

class RespondController extends StateNotifier<RespondState> {
  RespondController(this._repository) : super(const RespondState());

  final ReponseRepository _repository;

  Future<bool> respond(String reponseId, ReponseStatut statut) async {
    state = const RespondState(isLoading: true);
    try {
      await _repository.respond(reponseId, statut);
      state = const RespondState();
      return true;
    } catch (_) {
      state = const RespondState(hasError: true);
      return false;
    }
  }
}
