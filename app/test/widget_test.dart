import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matsvep/app.dart';

void main() {
  testWidgets('the app starts with its localised shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MatsvepApp()));
    expect(find.byType(AppShell), findsOneWidget);
  });
}
