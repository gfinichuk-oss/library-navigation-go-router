import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('guard (redirect + refreshListenable)', () {
    testWidgets('бронювання без входу -> вхід -> автоматичне повернення',
        (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_4');
      await tapKey(tester, 'reserve_button');

      // Гостя перенаправлено на вхід із запам'ятованою адресою.
      expect(currentLocation(tester), startsWith('/login'));
      expect(find.byKey(const ValueKey('login_hint')), findsOneWidget);

      await fillLogin(tester);

      // Після входу - саме бронювання, а не каталог.
      expect(currentLocation(tester), '/catalog/book/4/reserve');
      expect(find.byKey(const ValueKey('pick_date_button')), findsOneWidget);
    });

    testWidgets('валідація форми входу не пускає з порожніми полями',
        (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_4');
      await tapKey(tester, 'reserve_button');
      await tapKey(tester, 'login_button');
      expect(currentLocation(tester), startsWith('/login'));
      expect(find.text('Номер квитка - 6 цифр'), findsOneWidget);
    });

    testWidgets('вихід на захищеному екрані повертає на вхід', (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'book_5');
      await tapKey(tester, 'reserve_button');
      await fillLogin(tester);
      expect(currentLocation(tester), '/catalog/book/5/reserve');

      appState(tester).logout();
      await tester.pumpAndSettle();
      expect(currentLocation(tester), startsWith('/login'));
    });

    testWidgets('захищений deep link спершу веде на вхід', (tester) async {
      await pumpApp(tester, initialLocation: '/catalog/book/2/reserve');
      expect(currentLocation(tester), startsWith('/login'));
      await fillLogin(tester);
      expect(currentLocation(tester), '/catalog/book/2/reserve');
    });
  });

  group('повернення результату і PopScope', () {
    Future<void> openReserveAsReader(WidgetTester tester, String key) async {
      await pumpApp(tester);
      appState(tester).login(
        const ReaderStub().reader,
      );
      await tester.pumpAndSettle();
      await tapKey(tester, key);
      await tapKey(tester, 'reserve_button');
    }

    testWidgets('дата з екрана вибору повертається на картку бронювання',
        (tester) async {
      await openReserveAsReader(tester, 'book_1');
      expect(find.text('Дата повернення: не обрана'), findsOneWidget);

      await tapKey(tester, 'pick_date_button');
      expect(currentLocation(tester), '/catalog/book/1/reserve/return-date');
      await tapKey(tester, 'date_option_14');
      await tapKey(tester, 'select_date_button');

      expect(currentLocation(tester), '/catalog/book/1/reserve');
      expect(find.text('Дата повернення: не обрана'), findsNothing);
      expect(find.byKey(const ValueKey('return_date_text')), findsOneWidget);
    });

    testWidgets('підтвердження додає книгу у «Мої книги»', (tester) async {
      await openReserveAsReader(tester, 'book_1');
      await tapKey(tester, 'pick_date_button');
      await tapKey(tester, 'date_option_7');
      await tapKey(tester, 'select_date_button');
      await tapKey(tester, 'confirm_reserve_button');

      expect(currentLocation(tester), '/my-books');
      expect(find.byKey(const ValueKey('reservation_1')), findsOneWidget);

      await tapKey(tester, 'cancel_1');
      expect(find.byKey(const ValueKey('reservation_1')), findsNothing);
    });

    testWidgets('PopScope: вихід з обраною датою - лише після підтвердження',
        (tester) async {
      await openReserveAsReader(tester, 'book_1');
      await tapKey(tester, 'pick_date_button');
      await tapKey(tester, 'date_option_7');
      await tapKey(tester, 'select_date_button');

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Незбережені зміни'), findsOneWidget);
      expect(currentLocation(tester), '/catalog/book/1/reserve');

      await tapKey(tester, 'discard_stay');
      expect(currentLocation(tester), '/catalog/book/1/reserve');

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapKey(tester, 'discard_leave');
      expect(currentLocation(tester), '/catalog/book/1');
    });

    testWidgets('PopScope: форма профілю з незбереженими змінами',
        (tester) async {
      await pumpApp(tester);
      appState(tester).login(const ReaderStub().reader);
      await tester.pumpAndSettle();

      await tapText(tester, 'Профіль');
      await tapKey(tester, 'edit_profile_button');
      expect(currentLocation(tester), '/profile/edit');

      // Без змін - вихід одразу, без діалогу.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/profile');

      await tapKey(tester, 'edit_profile_button');
      await tester.enterText(
          find.byKey(const ValueKey('name_field')), 'Інше імя');
      await tester.pump(); // PopScope оновлюється після перебудови
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Незбережені зміни'), findsOneWidget);

      await tapKey(tester, 'discard_leave');
      expect(currentLocation(tester), '/profile');
      expect(find.text('Інше імя'), findsNothing);
    });

    testWidgets('збереження профілю виходить без діалогу', (tester) async {
      await pumpApp(tester);
      appState(tester).login(const ReaderStub().reader);
      await tester.pumpAndSettle();

      await tapText(tester, 'Профіль');
      await tapKey(tester, 'edit_profile_button');
      await tester.enterText(
          find.byKey(const ValueKey('name_field')), 'Марія');
      await tapKey(tester, 'save_profile_button');

      expect(currentLocation(tester), '/profile');
      expect(find.text('Марія'), findsOneWidget);
    });
  });
}
