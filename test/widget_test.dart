import 'package:flutter_test/flutter_test.dart';

import 'package:pawmily_app/main.dart';

void main() {
  testWidgets('Welcome screen menampilkan tombol utama', (tester) async {
    await tester.pumpWidget(const PawMilyApp());
    expect(find.text('Start Your Journey'), findsOneWidget);
    expect(find.textContaining('Already have an account?'), findsOneWidget);
  });
}
