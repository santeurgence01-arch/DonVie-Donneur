import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/features/notifications/data/demande_summary_model.dart';

class DemandeSummaryRepository {
  DemandeSummaryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<DemandeSummary?> watchOne(String demandeId) {
    return _firestore
        .collection('demandes')
        .doc(demandeId)
        .snapshots()
        .map((doc) => doc.exists ? DemandeSummary.fromDoc(doc) : null);
  }
}
