
import 'package:flutter_test/flutter_test.dart';
import 'package:tenant_trail/main.dart';

void main() {
  testWidgets('Welcome screen displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const TenantTrailApp());

    expect(find.text('Tenant Trail'), findsOneWidget);
    expect(find.text('A shared record. A fair outcome.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
