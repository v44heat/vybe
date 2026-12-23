import 'package:events/app.dart';
import 'package:events/features/authentication.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuth extends AuthController {
  FakeAuth(this.user);
  final User? user;
  @override
  Future<User?> build() async => user;
}

void main() {
  Future<void> open(WidgetTester tester, User? user) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [authProvider.overrideWith(() => FakeAuth(user))],
        child: const VybeApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('signed-out users see login', (tester) async {
    await open(tester, null);
    expect(find.text('Log in to VYBE'), findsOneWidget);
  });

  for (final entry in {'STUDENT': 'Student', 'ORGANIZER': 'Organizer', 'ADMIN': 'Admin'}.entries) {
    testWidgets('${entry.key} opens its dashboard', (tester) async {
      await open(tester, User({'full_name': 'Test', 'role': entry.key}));
      expect(find.text('${entry.value} dashboard'), findsOneWidget);
    });
  }
}
