import 'package:flutter/material.dart';

import '../models/book.dart';

/// Картка книги в каталозі.
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        key: ValueKey('book_${book.id}'),
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(book.title),
        subtitle: Text('${book.author} · ${book.genre}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
