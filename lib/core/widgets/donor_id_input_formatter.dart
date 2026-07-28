import 'package:flutter/services.dart';

/// Formate la saisie de l'identifiant donneur au format `xxxx-xxxx-xxxx-
/// xxxx` (§4.1) : insère les tirets automatiquement, force la casse
/// minuscule et ignore tout caractère hors de l'alphabet utilisé par
/// `_generateDonorId` côté app Structure
/// (`lib/features/donors/data/donor_repository.dart`) — lettres sans
/// `l`/`o` (ambiguës avec `1`/`0`), chiffres sans `0`/`1`, et `!$%?`.
class DonorIdInputFormatter extends TextInputFormatter {
  static const _charset = 'abcdefghijkmnpqrstuvwxyz23456789!\$%?';
  static const _blockLength = 4;
  static const _blockCount = 4;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.toLowerCase();
    final buffer = StringBuffer();
    for (final char in raw.split('')) {
      if (buffer.length >= _blockLength * _blockCount) break;
      if (_charset.contains(char)) buffer.write(char);
    }
    final stripped = buffer.toString();

    final formatted = StringBuffer();
    for (var i = 0; i < stripped.length; i++) {
      if (i > 0 && i % _blockLength == 0) formatted.write('-');
      formatted.write(stripped[i]);
    }

    final text = formatted.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
