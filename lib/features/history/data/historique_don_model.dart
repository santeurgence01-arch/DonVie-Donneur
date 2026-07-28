import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';

/// Doc `historique_dons/{id}` — mouvement de stock, filtré ici sur ceux
/// liés au donneur connecté (`donneurId`). Lecture seule côté app Donneur
/// (§4.5) : ces mouvements ne sont écrits que par l'app Structure.
class HistoriqueDonModel {
  const HistoriqueDonModel({
    required this.id,
    required this.structureId,
    required this.groupeSanguin,
    required this.type,
    required this.quantite,
    required this.motif,
    this.donneurId,
    this.donneurNom,
    this.date,
  });

  final String id;
  final String structureId;
  final String groupeSanguin;
  final MouvementType type;
  final int quantite;
  final String motif;
  final String? donneurId;
  final String? donneurNom;
  final DateTime? date;

  factory HistoriqueDonModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return HistoriqueDonModel(
      id: doc.id,
      structureId: data['structureId'] as String? ?? '',
      groupeSanguin: data['groupeSanguin'] as String? ?? '',
      type: (data['type'] as String?) == 'sortie'
          ? MouvementType.sortie
          : MouvementType.entree,
      quantite: (data['quantite'] as num?)?.toInt() ?? 0,
      motif: data['motif'] as String? ?? '',
      donneurId: data['donneurId'] as String?,
      donneurNom: data['donneurNom'] as String?,
      date: (data['date'] as Timestamp?)?.toDate(),
    );
  }
}
