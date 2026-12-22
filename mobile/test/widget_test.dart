import 'package:events/app.dart';
import 'package:events/core/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash shows branding, then opens home', (tester) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [healthProvider.overrideWith((ref) async => 'Connected to VYBE')],
        child: const VybeApp()));
    expect(find.text('VYBE'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Connected to VYBE'), findsOneWidget);
  });
}
