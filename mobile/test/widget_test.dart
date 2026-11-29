import 'package:civicvoice/main.dart';
import 'package:civicvoice/providers/app_state.dart';
import 'package:civicvoice/utils/strings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('role cards are visible and Citizen opens home', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final app = AppState();
    await app.load();

    await tester.pumpWidget(CivicVoiceApp(app));
    await tester.pumpAndSettle();
    expect(find.text('Citizen'), findsOneWidget);
    expect(find.text('Government Official'), findsOneWidget);

    await tester.tap(find.text('Citizen'));
    await tester.pumpAndSettle();
    expect(find.text(tr('ta', 'report')), findsOneWidget); // Tamil by default
    expect(find.text(tr('ta', 'my_complaints')), findsOneWidget);
  });
}
