import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/books_data.dart';
import '../models/format.dart';
import '../router.dart';
import '../state/app_state.dart';

/// Вкладка «Мої книги»: список бронювань користувача.
class MyBooksScreen extends StatelessWidget {
  const MyBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    Widget body;
    if (!app.isLoggedIn) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Увійдіть, щоб побачити заброньовані книги'),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey('my_books_login'),
              onPressed: () => context.push(loginLocation('/my-books')),
              child: const Text('Увійти'),
            ),
          ],
        ),
      );
    } else if (app.reservations.isEmpty) {
      body = const Center(child: Text('Заброньованих книг поки немає'));
    } else {
      body = ListView(
        children: [
          for (final r in app.reservations)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                key: ValueKey('reservation_${r.bookId}'),
                leading: const Icon(Icons.bookmark),
                title: Text(findBook(r.bookId)?.title ?? r.bookId),
                subtitle: Text('Повернути до ${formatDate(r.returnDate)}'),
                trailing: IconButton(
                  key: ValueKey('cancel_${r.bookId}'),
                  tooltip: 'Скасувати бронювання',
                  icon: const Icon(Icons.close),
                  onPressed: () => app.cancel(r.bookId),
                ),
                onTap: () => context.push('/catalog/book/${r.bookId}'),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Мої книги')),
      body: body,
    );
  }
}
