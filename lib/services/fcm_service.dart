// TODO(phase-2): notifications push Firebase Cloud Messaging.
//
// Hors périmètre du MVP (voir plan d'implémentation) : ce fichier est un
// point d'extension volontairement laissé vide. Quand FCM sera
// implémenté, ajouter la dépendance `firebase_messaging` au pubspec,
// demander la permission de notification, enregistrer le token FCM sur
// le document `donneurs/{id}` (nouveau champ, ex. `fcmToken`), et gérer
// la réception au premier plan / arrière-plan ici.
class FcmService {
  const FcmService();

  Future<void> initialize() async {
    // Non implémenté — voir commentaire ci-dessus.
  }
}
