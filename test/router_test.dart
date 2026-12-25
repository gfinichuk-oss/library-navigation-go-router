import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_router/models/books_data.dart';

import 'helpers.dart';

void main() {
  group('дерево маршрутів', () {
    testWidgets('каталог показує всі книги, фільтр змінює адресу',
        (tester) async {
      await pumpApp(tester);
      expect(books.length, inInclusiveRange(15, 20));
      expect(find.byKey(const ValueKey('book_1')), findsOneWidget);

      await tapKey(tester, 'genre_Фантастика');
      expect(currentLocation(tester),
          '/catalog?genre=${Uri.encodeQueryComponent('Фантастика')}');
      expect(find.byKey(const ValueKey('book_6')), findsOneWidget);
      expect(find.byKey(const ValueKey('book_1')), findsNothing);
    });

    testWidgets('параметр шляху: екран книги відкривається за bookId',
        (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_3');
      expect(currentLocation(tester), '/catalog/book/3');
      expect(find.text('Кобзар'), findsWidgets);
    });

    testWidgets('невідома адреса показує errorBuilder', (tester) async {
      await pumpApp(tester, initialLocation: '/nothing/here');
      expect(find.byKey(const ValueKey('not_found_title')), findsOneWidget);
      expect(find.text('/nothing/here'), findsOneWidget);

      await tapKey(tester, 'not_found_home');
      expect(currentLocation(tester), '/catalog');
    });

    testWidgets('go зі стартової адреси / веде в каталог', (tester) async {
      await pumpApp(tester, initialLocation: '/');
      expect(currentLocation(tester), '/catalog');
    });
  });

  group('вкладки (StatefulShellRoute)', () {
    testWidgets('відкрита книга не зникає після переходу в «Профіль» і назад',
        (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_2');
      expect(currentLocation(tester), '/catalog/book/2');

      await tapText(tester, 'Профіль');
      expect(currentLocation(tester), '/profile');

      await tapText(tester, 'Каталог');
      expect(currentLocation(tester), '/catalog/book/2');
      expect(find.byKey(const ValueKey('book_title')), findsOneWidget);
    });

    testWidgets('повторний тап по активній вкладці повертає на її початок',
        (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_2');
      await tapText(tester, 'Каталог');
      expect(currentLocation(tester), '/catalog');
    });
  });

  group('deep link', () {
    testWidgets('/catalog/book/<id> відкриває книгу, «Назад» веде до каталогу',
        (tester) async {
      await pumpApp(tester, initialLocation: '/catalog/book/7');
      expect(currentLocation(tester), '/catalog/book/7');
      expect(find.text('451 градус за Фаренгейтом'), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/catalog');
    });

    testWidgets('невідомий id не ламає застосунок', (tester) async {
      await pumpApp(tester, initialLocation: '/catalog/book/999');
      expect(find.textContaining('не знайдено'), findsOneWidget);
    });
  });
}
