import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:library_router/app.dart';
import 'package:library_router/models/reader.dart';
import 'package:library_router/state/app_state.dart';

/// Запускає застосунок у вікні телефона.
Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = '/catalog',
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LibraryApp(initialLocation: initialLocation));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Поточна адреса роутера.
String currentLocation(WidgetTester tester) {
  final context = tester.element(find.byType(Scaffold).last);
  final config = GoRouter.of(context).routerDelegate.currentConfiguration;
  return config.uri.toString();
}

AppState appState(WidgetTester tester) =>
    AppScope.read(tester.element(find.byType(Scaffold).first));

/// Входить через форму входу (екран входу вже відкритий).
Future<void> fillLogin(WidgetTester tester) async {
  await tester.enterText(find.byKey(const ValueKey('name_field')), 'Олена');
  await tester.enterText(find.byKey(const ValueKey('card_field')), '123456');
  await tapKey(tester, 'login_button');
}

/// Тестовий читач.
class ReaderStub {
  const ReaderStub();
  Reader get reader => const Reader(name: 'Олена', cardNumber: '123456');
}
