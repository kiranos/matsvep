import 'package:material_ui/material_ui.dart';
import 'package:matsvep/l10n/app_localizations.dart';

class MatsvepApp extends StatelessWidget {
  const MatsvepApp({super.key, this.localeOverride});

  final Locale? localeOverride;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: localeOverride,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        return deviceLocale?.languageCode == 'en'
            ? const Locale('en')
            : const Locale('sv');
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.weekTab,
      l10n.searchTab,
      l10n.wishlistTab,
      l10n.settingsTab,
    ];
    final icons = [
      Icons.calendar_today_outlined,
      Icons.search,
      Icons.favorite_border,
      Icons.settings_outlined,
    ];
    final content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(selectedIndex == 0 ? l10n.foundationTitle : labels[selectedIndex],
              style: Theme.of(context).textTheme.headlineMedium),
          if (selectedIndex == 0) Text(l10n.foundationBody),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return content;
          }
          return Row(
            children: [
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) => setState(() => selectedIndex = index),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (var index = 0; index < labels.length; index++)
                    NavigationRailDestination(
                      icon: Icon(icons[index]),
                      label: Text(labels[index]),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: content),
            ],
          );
        },
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 700
          ? NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) => setState(() => selectedIndex = index),
              destinations: [
                for (var index = 0; index < labels.length; index++)
                  NavigationDestination(icon: Icon(icons[index]), label: labels[index]),
              ],
            )
          : null,
    );
  }
}
