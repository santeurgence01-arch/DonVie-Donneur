class BloodType {
  final String value;
  final String label;

  const BloodType(this.value, this.label);
}

const List<BloodType> kBloodTypes = [
  BloodType('O+', 'O+'),
  BloodType('O-', 'O-'),
  BloodType('A+', 'A+'),
  BloodType('A-', 'A-'),
  BloodType('B+', 'B+'),
  BloodType('B-', 'B-'),
  BloodType('AB+', 'AB+'),
  BloodType('AB-', 'AB-'),
];

enum UrgencyLevel {
  normal('normal', 'Normal'),
  urgent('urgent', 'Urgent'),
  critique('critique', 'Critique');

  const UrgencyLevel(this.value, this.label);

  final String value;
  final String label;

  static UrgencyLevel fromValue(String value) => UrgencyLevel.values.firstWhere(
    (e) => e.value == value,
    orElse: () => UrgencyLevel.normal,
  );
}

enum ReponseStatut { enAttente, confirme, decline }

enum MouvementType { entree, sortie }

/// Délai réglementaire par défaut avant un prochain don (§4.2) — valeur
/// placeholder, à ajuster si une valeur réglementaire précise est fournie.
const int kDelaiProchainDonJours = 56;
