/// Formate une date en texte relatif court ("à l'instant", "il y a 5 min",
/// "hier à 14h30", "12/03 à 14h30") — utilisé pour l'heure de réception
/// d'une notification (§4.3.1).
String formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inMinutes < 1) return "à l'instant";
  if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
  if (diff.inHours < 24 && now.day == date.day) {
    return 'il y a ${diff.inHours} h';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  if (date.year == yesterday.year &&
      date.month == yesterday.month &&
      date.day == yesterday.day) {
    return 'hier à ${hh}h$mm';
  }
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')} à ${hh}h$mm';
}
