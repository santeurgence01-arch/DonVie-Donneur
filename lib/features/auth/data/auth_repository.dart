import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Dérive l'adresse e-mail Firebase Auth synthétique correspondant à un
/// identifiant donneur. Doit rester identique à la fonction du même nom
/// côté app Structure
/// (lib/features/donors/data/donor_repository.dart) — l'identifiant
/// contient des symboles (`!$%?`) refusés par le validateur d'e-mail de
/// Firebase Auth malgré leur validité RFC 5322, d'où l'encodage
/// hexadécimal plutôt que l'identifiant brut.
String donorAuthEmail(String identifiantDon) {
  final hex = identifiantDon.codeUnits
      .map((c) => c.toRadixString(16).padLeft(2, '0'))
      .join();
  return '$hex@donvie.app';
}

class DonorAccountDisabledException implements Exception {}

class AuthRepository {
  AuthRepository(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  /// Connexion par identifiant donneur (§4.1). Pas de backend Cloud
  /// Functions : le compte Firebase Auth associé a été créé par l'app
  /// Structure lors de l'enregistrement du donneur (même transformation
  /// [donorAuthEmail], mot de passe = l'identifiant lui-même), avec un
  /// uid qui EST l'id du document `donneurs/{id}` correspondant — voir
  /// firebase/firestore.rules.
  Future<void> signInWithDonorId(String identifiantDon) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: donorAuthEmail(identifiantDon),
      password: identifiantDon,
    );
    final uid = credential.user!.uid;

    final doc = await _firestore.collection('donneurs').doc(uid).get();
    final actif = doc.data()?['actif'] as bool? ?? true;
    if (!actif) {
      await _firebaseAuth.signOut();
      throw DonorAccountDisabledException();
    }
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
