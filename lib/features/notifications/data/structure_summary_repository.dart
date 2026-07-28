import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/features/notifications/data/structure_summary_model.dart';

class StructureSummaryRepository {
  StructureSummaryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<StructureSummary?> watchOne(String structureId) {
    return _firestore
        .collection('structures')
        .doc(structureId)
        .snapshots()
        .map((doc) => doc.exists ? StructureSummary.fromDoc(doc) : null);
  }
}
