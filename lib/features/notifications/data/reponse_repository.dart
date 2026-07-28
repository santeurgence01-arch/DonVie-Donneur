import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/core/constants/app_constants.dart';
import 'package:health_emergency_giver/features/notifications/data/reponse_model.dart';

class ReponseRepository {
  ReponseRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('reponses');

  Stream<List<ReponseModel>> watchMine(String donneurId) {
    return _collection
        .where('donneurId', isEqualTo: donneurId)
        .orderBy('notifiedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReponseModel.fromDoc).toList());
  }

  Stream<ReponseModel?> watchOne(String reponseId) {
    return _collection.doc(reponseId).snapshots().map(
      (doc) => doc.exists ? ReponseModel.fromDoc(doc) : null,
    );
  }

  /// Confirme ou décline une notification — §4.3.2. Équivalent client de
  /// la Cloud Function `repondreADemande` évoquée par le cahier des
  /// charges : une simple mise à jour de champ ne nécessite pas de
  /// logique serveur, les règles Firestore garantissent qu'un donneur ne
  /// peut modifier que sa propre réponse et uniquement vers ces deux
  /// statuts (voir firebase/firestore.rules).
  Future<void> respond(String reponseId, ReponseStatut statut) {
    assert(statut != ReponseStatut.enAttente);
    final value = statut == ReponseStatut.confirme ? 'confirme' : 'decline';
    return _collection.doc(reponseId).update({
      'statut': value,
      'respondedAt': FieldValue.serverTimestamp(),
    });
  }
}
