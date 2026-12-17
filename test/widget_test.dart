import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/core/widgets/brand_mark.dart';

void main() {
  testWidgets('BrandMark renders at the requested size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: Center(child: BrandMark(size: 72))),
      ),
    );

    expect(find.byType(BrandMark), findsOneWidget);
    expect(tester.getSize(find.byType(BrandMark)), const Size(72, 72));
  });
}
