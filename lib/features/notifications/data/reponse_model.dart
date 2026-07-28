import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';

/// Doc `reponses/{id}` — réponse (ou notification en attente) du donneur
/// connecté à une demande. Champs identiques à `ReponseModel` de l'app
/// Structure (lib/features/requests/data/demande_model.dart) — pas de
/// package partagé entre les deux apps, donc copie champ pour champ.
class ReponseModel {
  const ReponseModel({
    required this.id,
    required this.demandeId,
    required this.structureId,
    required this.donneurId,
    required this.donneurNom,
    required this.donneurTelephone,
    required this.donneurGroupeSanguin,
    required this.distanceKm,
    required this.statut,
    this.notifiedAt,
    this.respondedAt,
  });

  final String id;
  final String demandeId;
  final String structureId;
  final String donneurId;
  final String donneurNom;
  final String donneurTelephone;
  final String donneurGroupeSanguin;
  final double distanceKm;
  final ReponseStatut statut;
  final DateTime? notifiedAt;
  final DateTime? respondedAt;

  bool get isAnswered => statut != ReponseStatut.enAttente;

  factory ReponseModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final statutStr = data['statut'] as String? ?? 'en_attente';
    return ReponseModel(
      id: doc.id,
      demandeId: data['demandeId'] as String? ?? '',
      structureId: data['structureId'] as String? ?? '',
      donneurId: data['donneurId'] as String? ?? '',
      donneurNom: data['donneurNom'] as String? ?? '',
      donneurTelephone: data['donneurTelephone'] as String? ?? '',
      donneurGroupeSanguin: data['donneurGroupeSanguin'] as String? ?? '',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      statut: switch (statutStr) {
        'confirme' => ReponseStatut.confirme,
        'decline' => ReponseStatut.decline,
        _ => ReponseStatut.enAttente,
      },
      notifiedAt: (data['notifiedAt'] as Timestamp?)?.toDate(),
      respondedAt: (data['respondedAt'] as Timestamp?)?.toDate(),
    );
  }
}
