import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/reader.dart';
import '../state/app_state.dart';
import '../widgets/confirm_discard.dart';
import '../widgets/reader_fields.dart';

/// Форма профілю (ім'я та номер читацького квитка).
///
/// Контролери тексту - ефемерний стан цього екрана, звільняються в dispose().
/// PopScope не випускає з екрана, поки є незбережені зміни.
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _card;
  late final Reader _original;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _original = AppScope.read(context).reader ??
        const Reader(name: '', cardNumber: '');
    _name = TextEditingController(text: _original.name)..addListener(_onEdit);
    _card = TextEditingController(text: _original.cardNumber)
      ..addListener(_onEdit);
  }

  @override
  void dispose() {
    _name.dispose();
    _card.dispose();
    super.dispose();
  }

  void _onEdit() => setState(() {});

  bool get _dirty =>
      !_saved &&
      (_name.text.trim() != _original.name ||
          _card.text.trim() != _original.cardNumber);

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppScope.read(context).updateReader(
      Reader(name: _name.text.trim(), cardNumber: _card.text.trim()),
    );
    setState(() => _saved = true);
    // canPop оновиться лише після перебудови, тому виходимо після кадру.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!_dirty) {
          context.pop();
          return;
        }
        final leave = await confirmDiscard(context);
        if (leave && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Редагування профілю')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ReaderFields(nameController: _name, cardController: _card),
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('save_profile_button'),
                onPressed: _save,
                child: const Text('Зберегти'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
