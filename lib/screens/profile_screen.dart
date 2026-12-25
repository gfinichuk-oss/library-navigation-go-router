import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';
import '../state/app_state.dart';

/// Вкладка «Профіль»: дані читача; форму винесено на /profile/edit.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final reader = app.reader;

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: reader == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ви не увійшли в систему.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const ValueKey('profile_login'),
                    onPressed: () => context.push(loginLocation('/profile')),
                    child: const Text('Увійти'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(reader.name, key: const ValueKey('reader_name')),
                    subtitle: Text('Квиток № ${reader.cardNumber}'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('edit_profile_button'),
                    onPressed: () => context.push('/profile/edit'),
                    icon: const Icon(Icons.edit),
                    label: const Text('Редагувати профіль'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const ValueKey('logout_button'),
                    onPressed: app.logout,
                    child: const Text('Вийти'),
                  ),
                ],
              ),
      ),
    );
  }
}
