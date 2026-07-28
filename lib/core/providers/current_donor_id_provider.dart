import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_emergency_giver/features/auth/application/auth_providers.dart';

/// L'uid Firebase Auth du donneur connecté == l'id de son document
/// `donneurs/{id}` (fixé par la Cloud Function `connexionParId` lors de la
/// création du Custom Token).
final currentDonorIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});
