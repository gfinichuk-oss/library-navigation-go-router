import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/books_data.dart';
import '../models/format.dart';
import '../state/app_state.dart';
import '../widgets/confirm_discard.dart';

/// Бронювання книги (захищений маршрут, відкривається поверх нижньої панелі).
///
/// Дату повернення обирають на окремому екрані: `context.push<DateTime>(...)`
/// повертає її сюди через `context.pop(date)`.
class ReserveScreen extends StatefulWidget {
  const ReserveScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  DateTime? _returnDate;

  Future<void> _pickDate() async {
    final picked = await context
        .push<DateTime>('/catalog/book/${widget.bookId}/reserve/return-date');
    if (picked != null && mounted) {
      setState(() => _returnDate = picked);
    }
  }

  void _confirm() {
    final date = _returnDate;
    if (date == null) return;
    AppScope.read(context).reserve(widget.bookId, date);
    context.go('/my-books');
  }

  @override
  Widget build(BuildContext context) {
    final book = findBook(widget.bookId);
    final theme = Theme.of(context);

    return PopScope(
      // Обрана, але не підтверджена дата - це незбережена зміна.
      canPop: _returnDate == null,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmDiscard(context);
        if (leave && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Бронювання')),
        body: book == null
            ? const Center(child: Text('Книгу не знайдено'))
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(book.title,
                                style: theme.textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text(book.author),
                            const Divider(height: 28),
                            Text(
                              _returnDate == null
                                  ? 'Дата повернення: не обрана'
                                  : 'Дата повернення: ${formatDate(_returnDate!)}',
                              key: const ValueKey('return_date_text'),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      key: const ValueKey('pick_date_button'),
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event),
                      label: const Text('Обрати дату повернення'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const ValueKey('confirm_reserve_button'),
                      onPressed: _returnDate == null ? null : _confirm,
                      child: const Text('Підтвердити бронювання'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
