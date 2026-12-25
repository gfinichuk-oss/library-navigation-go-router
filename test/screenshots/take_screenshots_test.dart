import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_router/app.dart';

import '../helpers.dart';

/// Генерує docs/screenshots/*.png (по одному на кожен пункт «Що показати»).
///
/// Запуск: SCREENSHOTS=1 flutter test --update-goldens test/screenshots
/// Звичайний `flutter test` ці тести пропускає.
Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader(family);
  for (final f in files) {
    final file = File('$root/bin/cache/artifacts/material_fonts/$f');
    if (file.existsSync()) {
      loader.addFont(Future<ByteData>.value(
          ByteData.view(file.readAsBytesSync().buffer)));
    }
  }
  await loader.load();
}

final bool _enabled = Platform.environment['SCREENSHOTS'] == '1';

Future<void> _shoot(String name) => expectLater(
      find.byType(LibraryApp),
      matchesGoldenFile('../../docs/screenshots/$name.png'),
    );

void main() {
  setUpAll(() async {
    await _loadFont('Roboto',
        ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  testWidgets('1. Відкрита книга зберігається при перемиканні вкладок',
      (tester) async {
    await pumpApp(tester);
    await tapKey(tester, 'genre_Фантастика');
    await _shoot('1-catalog-filter');

    await tapKey(tester, 'book_8');
    await _shoot('2-book-open');

    await tapText(tester, 'Профіль');
    await _shoot('3-profile-tab');

    await tapText(tester, 'Каталог');
    await _shoot('4-book-restored');
  }, skip: !_enabled);

  testWidgets('2. Бронювання без входу -> вхід -> повернення', (tester) async {
    await pumpApp(tester);
    await tapKey(tester, 'book_4');
    await tapKey(tester, 'reserve_button');
    await _shoot('5-login-redirect');

    await fillLogin(tester);
    await _shoot('6-reserve-after-login');

    await tapKey(tester, 'pick_date_button');
    await tapKey(tester, 'date_option_14');
    await _shoot('7-date-screen');
    await tapKey(tester, 'select_date_button');
    await _shoot('8-date-returned');

    await tapKey(tester, 'confirm_reserve_button');
    await _shoot('9-my-books');
  }, skip: !_enabled);

  testWidgets('3. Deep link відкриває книгу', (tester) async {
    await pumpApp(tester, initialLocation: '/catalog/book/7');
    await _shoot('10-deeplink-book');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _shoot('11-deeplink-back-to-catalog');
  }, skip: !_enabled);

  testWidgets('4. PopScope і невідома адреса', (tester) async {
    await pumpApp(tester, initialLocation: '/login');
    await fillLogin(tester);
    await tapText(tester, 'Профіль');
    await tapKey(tester, 'edit_profile_button');
    await tester.enterText(find.byKey(const ValueKey('name_field')), 'Олена К.');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _shoot('12-popscope-dialog');
  }, skip: !_enabled);

  testWidgets('5. Невідома адреса', (tester) async {
    await pumpApp(tester, initialLocation: '/nothing/here');
    await _shoot('13-not-found');
  }, skip: !_enabled);
}
