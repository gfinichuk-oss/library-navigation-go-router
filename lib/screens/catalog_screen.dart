import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/books_data.dart';
import '../widgets/book_tile.dart';

/// Каталог із фільтром за жанром. Жанр живе в адресі: /catalog?genre=...
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, this.genre});

  final String? genre;

  @override
  Widget build(BuildContext context) {
    final visible =
        genre == null ? books : books.where((b) => b.genre == genre).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Каталог')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _GenreChip(label: 'Усі', selected: genre == null, genre: null),
                for (final g in genres)
                  _GenreChip(label: g, selected: genre == g, genre: g),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('Книг цього жанру немає'))
                : ListView.builder(
                    key: const ValueKey('catalog_list'),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final book = visible[index];
                      return BookTile(
                        book: book,
                        // push: фільтр залишається в стеку під екраном книги.
                        onTap: () => context.push('/catalog/book/${book.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.label,
    required this.selected,
    required this.genre,
  });

  final String label;
  final bool selected;
  final String? genre;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        key: ValueKey('genre_${genre ?? 'all'}'),
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          // go: замінює стек вкладки на /catalog з новим параметром запиту.
          final target = genre == null
              ? '/catalog'
              : Uri(path: '/catalog', queryParameters: {'genre': genre})
                  .toString();
          context.go(target);
        },
      ),
    );
  }
}
