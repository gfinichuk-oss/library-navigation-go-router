import 'package:flutter/foundation.dart';

/// Профіль читача: ім'я та номер читацького квитка.
@immutable
class Reader {
  const Reader({required this.name, required this.cardNumber});

  final String name;
  final String cardNumber;

  Reader copyWith({String? name, String? cardNumber}) =>
      Reader(name: name ?? this.name, cardNumber: cardNumber ?? this.cardNumber);
}
