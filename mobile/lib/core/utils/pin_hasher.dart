import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Utilidad para hashear PINs de hijos (almacenamiento local seguro básico).
abstract final class PinHasher {
  static String hash(String pin) {
    final bytes = utf8.encode('kingdom_quest:$pin');
    return sha256.convert(bytes).toString();
  }

  static bool verify(String pin, String storedHash) => hash(pin) == storedHash;
}
