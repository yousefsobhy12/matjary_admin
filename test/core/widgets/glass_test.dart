import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/core/widgets/glass.dart';

Widget _host(Widget child, {bool dark = false, bool reduceMotion = false}) {
  return MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Scaffold(
        body: AuroraBackground(child: Center(child: child)),
      ),
    ),
  );
}

void main() {
  testWidgets('GlassSurface renders child with backdrop blur', (tester) async {
    await tester.pumpWidget(_host(const GlassSurface(child: Text('glass'))));
    expect(find.text('glass'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('CountUpText settles on the formatted value', (tester) async {
    await tester.pumpWidget(_host(const CountUpText('12,480 EGP')));
    await tester.pumpAndSettle();
    expect(find.text('12,480 EGP'), findsOneWidget);
  });

  testWidgets('CountUpText is instant with reduce-motion', (tester) async {
    await tester.pumpWidget(_host(const CountUpText('47'), reduceMotion: true));
    expect(find.text('47'), findsOneWidget);
  });

  testWidgets('CountUpText leaves non-numeric values alone', (tester) async {
    await tester.pumpWidget(_host(const CountUpText('—')));
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('Sparkline paints for a real series, hides under 2 points', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const SizedBox(width: 120, child: Sparkline(values: [1, 4, 2]))),
    );
    expect(find.byType(CustomPaint), findsWidgets);

    await tester.pumpWidget(
      _host(const SizedBox(width: 120, child: Sparkline(values: [1]))),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('StatusPill renders its label in both themes', (tester) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        _host(
          const StatusPill(label: 'Shipped', color: Color(0xFF0E9594)),
          dark: dark,
        ),
      );
      expect(find.text('Shipped'), findsOneWidget);
    }
  });

  testWidgets('Empty/Loading/Error states render', (tester) async {
    await tester.pumpWidget(
      _host(const EmptyState(icon: Icons.inbox_outlined, message: 'Empty')),
    );
    expect(find.text('Empty'), findsOneWidget);

    await tester.pumpWidget(_host(const LoadingState()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    var retried = false;
    await tester.pumpWidget(
      _host(
        ErrorState(
          message: 'Boom',
          retryLabel: 'Retry',
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
