import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:perodua_qms_mobile/main.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets("Login screen renders prototype hero", (WidgetTester tester) async {
    await tester.pumpWidget(const PerodualQmsApp());
    await tester.pumpAndSettle();

    expect(find.textContaining("always taken care of"), findsOneWidget);
    expect(find.text("Log In"), findsWidgets);
  });
}
