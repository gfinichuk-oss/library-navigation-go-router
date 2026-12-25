import 'package:flutter_test/flutter_test.dart';
import 'package:library_router/router.dart';

void main() {
  test('loginLocation кодує повну адресу з параметрами запиту', () {
    final location = loginLocation('/catalog/book/3/reserve?x=1');
    final uri = Uri.parse(location);
    expect(uri.path, '/login');
    expect(uri.queryParameters['from'], '/catalog/book/3/reserve?x=1');
  });
}
