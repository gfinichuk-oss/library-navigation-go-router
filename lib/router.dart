import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/book_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_books_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/profile_edit_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reserve_screen.dart';
import 'screens/return_date_screen.dart';
import 'screens/scaffold_with_nav_bar.dart';
import 'state/app_state.dart';

/// Захищені маршрути: бронювання книги й екран вибору дати повернення.
final RegExp _protectedPath = RegExp(r'^/catalog/book/[^/]+/reserve');

/// Адреса екрана входу, після якого користувач повернеться на [from].
String loginLocation(String from) =>
    Uri(path: '/login', queryParameters: {'from': from}).toString();

/// Guard: гість не потрапляє на захищені маршрути, увійшовший не бачить /login.
///
/// Викликається при кожній навігації і при кожній зміні [AppState]
/// (через `refreshListenable`).
String? guard(AppState app, GoRouterState state) {
  final location = state.matchedLocation;

  if (!app.isLoggedIn && _protectedPath.hasMatch(location)) {
    // Запам'ятовуємо повну адресу разом із параметрами запиту.
    return loginLocation(state.uri.toString());
  }

  if (app.isLoggedIn && location == '/login') {
    final from = state.uri.queryParameters['from'];
    return (from != null && from.startsWith('/')) ? from : '/catalog';
  }

  return null;
}

/// Будує дерево маршрутів застосунку.
GoRouter createRouter(AppState app, {String initialLocation = '/catalog'}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: app,
    redirect: (context, state) => guard(app, state),
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/catalog'),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          // Вкладка «Каталог».
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                name: 'catalog',
                builder: (context, state) =>
                    CatalogScreen(genre: state.uri.queryParameters['genre']),
                routes: [
                  GoRoute(
                    path: 'book/:bookId',
                    name: 'book',
                    builder: (context, state) =>
                        BookScreen(bookId: state.pathParameters['bookId']!),
                    routes: [
                      // Відкривається поверх нижньої панелі.
                      GoRoute(
                        path: 'reserve',
                        name: 'reserve',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ReserveScreen(
                          bookId: state.pathParameters['bookId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'return-date',
                            name: 'return-date',
                            parentNavigatorKey: rootKey,
                            builder: (context, state) => ReturnDateScreen(
                              bookId: state.pathParameters['bookId']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Вкладка «Мої книги».
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-books',
                name: 'my-books',
                builder: (context, state) => const MyBooksScreen(),
              ),
            ],
          ),
          // Вкладка «Профіль».
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: 'profile-edit',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ProfileEditScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
