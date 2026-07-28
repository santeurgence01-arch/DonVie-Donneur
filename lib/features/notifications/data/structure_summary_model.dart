import 'package:cloud_firestore/cloud_firestore.dart';

/// Sous-ensemble minimal de `structures/{id}` utile à l'écran détail
/// notification (§4.3.2 : nom, adresse, localisation de la structure
/// demandeuse) — n'expose volontairement pas les champs opérationnels
/// admin (documents, critères, préférences de notification).
class StructureSummary {
  const StructureSummary({required this.nom, this.adresse, this.localisation});

  final String nom;
  final String? adresse;
  final GeoPoint? localisation;

  factory StructureSummary.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return StructureSummary(
      nom: data['nom'] as String? ?? '',
      adresse: data['adresse'] as String?,
      localisation: data['localisation'] as GeoPoint?,
    );
  }
}
