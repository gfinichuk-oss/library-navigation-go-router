import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/reader.dart';
import '../state/app_state.dart';
import '../widgets/reader_fields.dart';

/// Вхід. Після успішного входу сам екран нікуди не переходить: зміна стану
/// запускає `refreshListenable`, а `redirect` повертає користувача на [from].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.from});

  final String? from;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _card = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _card.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    AppScope.read(context).login(
      Reader(name: _name.text.trim(), cardNumber: _card.text.trim()),
    );
    // Основний шлях повернення - redirect + refreshListenable. Якщо роутер
    // після оновлення все ще показує цей екран (вхід відкрито поверх стеку),
    // переходимо на запам'ятовану адресу явно.
    final target = (widget.from != null && widget.from!.startsWith('/'))
        ? widget.from!
        : '/catalog';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = GoRouter.of(context);
      final current = router.routeInformationProvider.value.uri.path;
      if (current == '/login') router.go(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вхід')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.from != null && widget.from!.contains('/reserve'))
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Щоб забронювати книгу, увійдіть за читацьким квитком.',
                  key: ValueKey('login_hint'),
                ),
              ),
            ReaderFields(nameController: _name, cardController: _card),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('login_button'),
              onPressed: _submit,
              child: const Text('Увійти'),
            ),
          ],
        ),
      ),
    );
  }
}
