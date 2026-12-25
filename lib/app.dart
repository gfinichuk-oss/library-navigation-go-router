import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'state/app_state.dart';

/// Корінь застосунку: володіє станом і роутером та звільняє їх у dispose().
class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key, this.initialLocation = '/catalog'});

  /// Початкова адреса (у тестах так імітується відкриття за deep link).
  final String initialLocation;

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  late final AppState _state = AppState();
  late final GoRouter _router =
      createRouter(_state, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp.router(
        title: 'Бібліотека коледжу',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
