import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/features/history/data/historique_don_model.dart';

class HistoriqueRepository {
  HistoriqueRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('historique_dons');

  Stream<List<HistoriqueDonModel>> watchMine(String donneurId) {
    return _collection
        .where('donneurId', isEqualTo: donneurId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(HistoriqueDonModel.fromDoc).toList());
  }
}
