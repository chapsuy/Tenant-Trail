import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tenant_trail/core/widgets/tenant_trail_branding.dart';
import 'package:tenant_trail/main.dart';

void main() {
  testWidgets('Welcome carousel reaches the Get Started page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TenantTrailApp()));

    // Page 1: placeholder with Skip / Next controls.
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);

    // Advance to the last page (also stops the auto-slide timer).
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Page 3: branding and the Get Started button.
    expect(find.byType(TenantTrailBranding), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
  });
}