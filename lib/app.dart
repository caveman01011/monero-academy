import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'controllers/mining_controller.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lessons_screen.dart';
import 'screens/mining_screen.dart';

const _seed = Color(0xFFFF6600);

ThemeData _theme(Brightness brightness) {
  // « fidelity » garde un orange vif proche de la couleur Monero.
  final scheme = ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class MoneroAcademyApp extends StatelessWidget {
  const MoneroAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monero Academy',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const RootShell(),
    );
  }
}

/// Index des onglets du [RootShell].
abstract final class AppTab {
  static const home = 0;
  static const lessons = 1;
  static const lab = 2;
  static const history = 3;
}

/// Barre de navigation à 4 onglets, chaque onglet gardant son état.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  /// Onglet affiché. Partagé pour que n'importe quel écran puisse le changer,
  /// y compris ceux ouverts par-dessus avec `Navigator.push`.
  static final ValueNotifier<int> currentTab = ValueNotifier(AppTab.home);

  /// Change d'onglet et ferme les écrans ouverts par-dessus.
  static void goTo(BuildContext context, int tab) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    currentTab.value = tab;
  }

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = RootShell.currentTab.value;

  @override
  void initState() {
    super.initState();
    RootShell.currentTab.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    RootShell.currentTab.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    final index = RootShell.currentTab.value;
    if (index == _index) return;
    // Ne pas laisser le minage tourner hors du laboratoire.
    if (_index == AppTab.lab) context.read<MiningController>().stop();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          LessonsScreen(),
          MiningScreen(),
          HistoryScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => RootShell.currentTab.value = i,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Leçons',
          ),
          NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory),
            label: 'Laboratoire',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Historique',
          ),
        ],
      ),
    );
  }
}
