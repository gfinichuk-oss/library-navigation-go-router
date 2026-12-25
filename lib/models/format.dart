/// Форматує дату як дд.мм.рррр.
String formatDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year}';
}

/// Дата без часу (початок доби).
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
