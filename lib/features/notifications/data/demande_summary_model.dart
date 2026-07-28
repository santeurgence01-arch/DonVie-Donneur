import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';

/// Sous-ensemble minimal de `demandes/{id}` utile à l'écran détail
/// notification (§4.3.2 : groupes sanguins recherchés, niveau d'urgence).
class DemandeSummary {
  const DemandeSummary({
    required this.groupesSanguins,
    required this.niveauUrgence,
    this.createdAt,
  });

  final List<String> groupesSanguins;
  final UrgencyLevel niveauUrgence;
  final DateTime? createdAt;

  factory DemandeSummary.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return DemandeSummary(
      groupesSanguins: List<String>.from(
        data['groupesSanguins'] as List<dynamic>? ?? const [],
      ),
      niveauUrgence: UrgencyLevel.fromValue(
        data['niveauUrgence'] as String? ?? 'normal',
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
