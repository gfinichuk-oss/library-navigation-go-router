import 'package:flutter/material.dart';

/// Діалог підтвердження виходу з незбереженими змінами.
///
/// Діалог закривається через `Navigator` - це дозволений виняток із правила
/// «вся навігація через GoRouter».
Future<bool> confirmDiscard(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Незбережені зміни'),
      content: const Text('Вийти без збереження? Внесені зміни буде втрачено.'),
      actions: [
        TextButton(
          key: const ValueKey('discard_stay'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Залишитись'),
        ),
        FilledButton(
          key: const ValueKey('discard_leave'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Вийти'),
        ),
      ],
    ),
  );
  return result ?? false;
}
