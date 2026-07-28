import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_emergency_giver/features/home/data/donor_self_model.dart';

class DonorSelfRepository {
  DonorSelfRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('donneurs');

  Stream<DonorSelf?> watchSelf(String uid) {
    return _collection.doc(uid).snapshots().map(
      (doc) => doc.exists ? DonorSelf.fromDoc(doc) : null,
    );
  }

  Future<void> setDisponible(String uid, bool value) {
    return _collection.doc(uid).update({'disponible': value});
  }

  /// Met à jour les champs modifiables par le donneur lui-même (§4.4) —
  /// les règles Firestore n'autorisent que ce sous-ensemble de champs.
  Future<void> updateProfile({
    required String uid,
    String? adresse,
    String? telephone,
  }) {
    final data = <String, dynamic>{};
    if (adresse != null) data['adresse'] = adresse;
    if (telephone != null) data['telephone'] = telephone;
    if (data.isEmpty) return Future.value();
    return _collection.doc(uid).update(data);
  }
}
