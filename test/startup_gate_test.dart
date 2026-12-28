import 'package:finance_tracker/app/startup_gate.dart';
import 'package:finance_tracker/core/providers/finance_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Only the error path is covered here — the happy path requires mocking
/// google_sign_in's native plugin which is out of scope for unit tests.
/// Verified manually on device (see Section 8 of the project doc).
void main() {
  testWidgets('StartupGate shows error when GOOGLE_WEB_CLIENT_ID missing', (
    tester,
  ) async {
    // No --dart-define in `flutter test` → AppEnv.googleWebClientId == null
    // → AuthService.initialize throws AuthException.missing_client_id.
    final provider = FinanceProvider();
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: provider)],
        child: const MaterialApp(home: StartupGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cannot start'), findsOneWidget);
    expect(find.textContaining('GOOGLE_WEB_CLIENT_ID'), findsWidgets);
    expect(find.text('Retry'), findsOneWidget);
  });
}
