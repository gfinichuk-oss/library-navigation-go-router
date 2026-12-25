import 'package:flutter/widgets.dart';

import '../models/reader.dart';
import '../models/reservation.dart';

/// Єдине джерело стану застосунку: хто увійшов і які книги заброньовано.
///
/// Це [ChangeNotifier], тому його можна віддати в `GoRouter.refreshListenable`:
/// при вході й виході роутер перераховує `redirect`.
class AppState extends ChangeNotifier {
  Reader? _reader;
  List<Reservation> _reservations = const [];

  Reader? get reader => _reader;
  bool get isLoggedIn => _reader != null;
  List<Reservation> get reservations => _reservations;

  Reservation? reservationFor(String bookId) {
    for (final r in _reservations) {
      if (r.bookId == bookId) return r;
    }
    return null;
  }

  void login(Reader reader) {
    _reader = reader;
    notifyListeners();
  }

  void logout() {
    _reader = null;
    notifyListeners();
  }

  void updateReader(Reader reader) {
    _reader = reader;
    notifyListeners();
  }

  /// Додає бронювання (або змінює дату вже наявного для цієї книги).
  void reserve(String bookId, DateTime returnDate) {
    _reservations = List.unmodifiable([
      ..._reservations.where((r) => r.bookId != bookId),
      Reservation(bookId: bookId, returnDate: returnDate),
    ]);
    notifyListeners();
  }

  void cancel(String bookId) {
    _reservations = List.unmodifiable(
      _reservations.where((r) => r.bookId != bookId),
    );
    notifyListeners();
  }
}

/// Віддає [AppState] вниз по дереву; віджети, що викликають [of], перебудовуються
/// при зміні стану.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено вище по дереву віджетів');
    return scope!.notifier!;
  }

  /// Те саме, але без підписки на зміни (можна викликати з initState).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено вище по дереву віджетів');
    return scope!.notifier!;
  }
}
