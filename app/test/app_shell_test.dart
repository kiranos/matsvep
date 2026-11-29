import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matsvep/app.dart';
import 'package:matsvep/l10n/app_localizations.dart';

void main() {
  testWidgets('narrow shell uses the default Swedish locale and navigation bar',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: MatsvepApp()));
    final context = tester.element(find.byType(AppShell));
    final l10n = AppLocalizations.of(context);
    expect(l10n.localeName, 'sv');
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(l10n.foundationTitle), findsOneWidget);
    await tester.tap(find.text(l10n.searchTab));
    await tester.pump();
    expect(find.text(l10n.searchTab), findsWidgets);
  });

  testWidgets('wide shell uses English and navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(
      child: MatsvepApp(localeOverride: Locale('en')),
    ));
    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));
    expect(l10n.localeName, 'en');
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text(l10n.foundationTitle), findsOneWidget);
  });
}
