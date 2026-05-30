import 'package:flutter_test/flutter_test.dart';
import 'package:org_chart_app/main.dart';

void main() {
  testWidgets('App renders', (tester) async {
    await tester.pumpWidget(const OrgChartApp(showOnboarding: false, isDark: false));
    expect(find.text('Org Charts'), findsOneWidget);
  });
}
