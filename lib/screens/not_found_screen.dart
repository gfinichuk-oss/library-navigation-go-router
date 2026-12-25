import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Екран для невідомої адреси (GoRouter.errorBuilder).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Помилка')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 16),
              const Text('Сторінку не знайдено',
                  key: ValueKey('not_found_title')),
              const SizedBox(height: 8),
              Text(location, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('not_found_home'),
                onPressed: () => context.go('/catalog'),
                child: const Text('До каталогу'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
