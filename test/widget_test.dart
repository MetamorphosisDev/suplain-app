import 'package:flutter_test/flutter_test.dart';
import 'package:suplain_application/app.dart';
import 'package:suplain_application/core/routing/app_routes.dart';

void main() {
  testWidgets('App builds and shows welcome screen', (
    WidgetTester tester,
  ) async {
    final router = buildAppRouter(initialLocation: AppRoutes.welcome);

    await tester.pumpWidget(SuplainApp(router: router));

    // The welcome screen should be visible with its tagline text.
    expect(find.text('Suplain.'), findsOneWidget);
  });
}
