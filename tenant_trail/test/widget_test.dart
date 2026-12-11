import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tenant_trail/core/widgets/tenant_trail_branding.dart';
import 'package:tenant_trail/main.dart';

void main() {
  testWidgets('Welcome carousel reaches the Get Started page via swipe', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TenantTrailApp()));

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Next'), findsNothing);
    expect(find.text('Get Started'), findsNothing);

    await tester.fling(find.byType(Scaffold), const Offset(-400, 0), 1200);
    await tester.pumpAndSettle();

    await tester.fling(find.byType(Scaffold), const Offset(-400, 0), 1200);
    await tester.pumpAndSettle();

    expect(find.byType(TenantTrailBranding), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
