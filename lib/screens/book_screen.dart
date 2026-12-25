import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/books_data.dart';
import '../models/format.dart';
import '../state/app_state.dart';

/// Картка книги. Працює без `extra`: дані шукаються за bookId із адреси,
/// тому екран відкривається і за deep link.
class BookScreen extends StatelessWidget {
  const BookScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final book = findBook(bookId);
    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Книга')),
        body: Center(child: Text('Книгу з номером "$bookId" не знайдено')),
      );
    }

    final reservation = AppScope.of(context).reservationFor(book.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Книга')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(book.title,
              key: const ValueKey('book_title'),
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(book.author, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('${book.genre} · ${book.year}',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          Text(book.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 28),
          if (reservation != null)
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Заброньовано. Повернути до ${formatDate(reservation.returnDate)}',
                  key: const ValueKey('reserved_note'),
                ),
              ),
            )
          else
            FilledButton.icon(
              key: const ValueKey('reserve_button'),
              onPressed: () => context.push('/catalog/book/${book.id}/reserve'),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Забронювати'),
            ),
        ],
      ),
    );
  }
}
