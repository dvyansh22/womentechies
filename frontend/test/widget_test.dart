import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Suraksha routes from splash to login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SurakshaApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Suraksha'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Use demo access'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
