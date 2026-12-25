import 'package:flutter_test/flutter_test.dart';
import 'package:library_router/models/reader.dart';
import 'package:library_router/state/app_state.dart';

void main() {
  test('login/logout змінюють стан і сповіщають слухачів', () {
    final state = AppState();
    var calls = 0;
    state.addListener(() => calls++);

    expect(state.isLoggedIn, isFalse);
    state.login(const Reader(name: 'Олена', cardNumber: '123456'));
    expect(state.isLoggedIn, isTrue);
    state.logout();
    expect(state.isLoggedIn, isFalse);
    expect(calls, 2);
  });

  test('reserve замінює бронювання тієї ж книги, cancel його прибирає', () {
    final state = AppState();
    state.reserve('1', DateTime(2027, 1, 10));
    state.reserve('1', DateTime(2027, 1, 20));
    state.reserve('2', DateTime(2027, 1, 15));

    expect(state.reservations.length, 2);
    expect(state.reservationFor('1')!.returnDate, DateTime(2027, 1, 20));

    state.cancel('1');
    expect(state.reservationFor('1'), isNull);
    expect(() => state.reservations.add(state.reservations.first),
        throwsUnsupportedError);
  });
}
