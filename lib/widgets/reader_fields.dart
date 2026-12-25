import 'package:flutter/material.dart';

String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.length < 2) return "Введіть ім'я (мінімум 2 символи)";
  return null;
}

String? validateCard(String? value) {
  final text = value?.trim() ?? '';
  if (!RegExp(r'^\d{6}$').hasMatch(text)) {
    return 'Номер квитка - 6 цифр';
  }
  return null;
}

/// Поля «ім'я» і «номер читацького квитка» (використовуються у формі входу
/// та у формі редагування профілю).
class ReaderFields extends StatelessWidget {
  const ReaderFields({
    super.key,
    required this.nameController,
    required this.cardController,
  });

  final TextEditingController nameController;
  final TextEditingController cardController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          key: const ValueKey('name_field'),
          controller: nameController,
          decoration: const InputDecoration(
            labelText: "Ім'я",
            border: OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.next,
          validator: validateName,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('card_field'),
          controller: cardController,
          decoration: const InputDecoration(
            labelText: 'Номер читацького квитка',
            helperText: '6 цифр',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: validateCard,
        ),
      ],
    );
  }
}
