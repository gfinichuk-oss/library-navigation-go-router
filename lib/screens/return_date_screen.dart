import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/format.dart';

/// Вибір дати повернення. Результат віддається назад через `context.pop(date)`.
class ReturnDateScreen extends StatefulWidget {
  const ReturnDateScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<ReturnDateScreen> createState() => _ReturnDateScreenState();
}

class _ReturnDateScreenState extends State<ReturnDateScreen> {
  static const _offsets = [7, 14, 21, 28];

  late final DateTime _today = dateOnly(DateTime.now());
  int? _selectedOffset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дата повернення')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                for (final days in _offsets)
                  ListTile(
                    key: ValueKey('date_option_$days'),
                    leading: const Icon(Icons.event_available_outlined),
                    title: Text(
                      formatDate(_today.add(Duration(days: days))),
                    ),
                    subtitle: Text('через $days днів'),
                    selected: _selectedOffset == days,
                    trailing: _selectedOffset == days
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () => setState(() => _selectedOffset = days),
                  ),
              ],
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('select_date_button'),
                onPressed: _selectedOffset == null
                    ? null
                    : () => context
                        .pop(_today.add(Duration(days: _selectedOffset!))),
                child: const Text('Обрати'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
