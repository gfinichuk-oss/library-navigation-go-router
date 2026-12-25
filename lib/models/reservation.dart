import 'package:flutter/foundation.dart';

/// Бронювання книги: ідентифікатор книги й обрана дата повернення.
@immutable
class Reservation {
  const Reservation({required this.bookId, required this.returnDate});

  final String bookId;
  final DateTime returnDate;
}
