import 'package:cloud_firestore/cloud_firestore.dart';

/// Doc `donneurs/{id}` — vue "moi-même" du donneur connecté (id du
/// document == uid Firebase Auth, voir connexionParId).
class DonorSelf {
  const DonorSelf({
    required this.id,
    required this.structureId,
    required this.nom,
    required this.prenom,
    required this.age,
    required this.telephone,
    required this.groupeSanguin,
    required this.identifiantDon,
    this.adresse,
    this.localisation,
    this.actif = true,
    this.disponible = true,
    this.createdAt,
  });

  final String id;
  final String structureId;
  final String nom;
  final String prenom;
  final int age;
  final String telephone;
  final String groupeSanguin;
  final String identifiantDon;
  final String? adresse;
  final GeoPoint? localisation;
  final bool actif;
  final bool disponible;
  final DateTime? createdAt;

  String get nomComplet => '$prenom $nom';

  factory DonorSelf.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return DonorSelf(
      id: doc.id,
      structureId: data['structureId'] as String? ?? '',
      nom: data['nom'] as String? ?? '',
      prenom: data['prenom'] as String? ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      telephone: data['telephone'] as String? ?? '',
      groupeSanguin: data['groupeSanguin'] as String? ?? '',
      identifiantDon: data['identifiantDon'] as String? ?? '',
      adresse: data['adresse'] as String?,
      localisation: data['localisation'] as GeoPoint?,
      actif: data['actif'] as bool? ?? true,
      disponible: data['disponible'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
