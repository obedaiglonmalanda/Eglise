import 'package:material_ui/material_ui.dart';

import '../data/local_repository.dart';
import 'accueil_screen.dart';
import 'bible_screen.dart';
import 'cantiques_screen.dart';
import 'eglise_screen.dart';
import 'sermons_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.data,
  });

  final AppBundleData data;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AccueilScreen(
        data: widget.data,
        onNavigateTab: _navigateToTab,
      ),
      SermonsScreen(sermons: widget.data.sermons),
      CantiquesScreen(hymns: widget.data.hymns),
      BibleScreen(bible: widget.data.bible),
      EgliseScreen(
        churchInfo: widget.data.churchInfo,
        sermons: widget.data.sermons,
        hymns: widget.data.hymns,
        bible: widget.data.bible,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.record_voice_over_outlined),
            selectedIcon: Icon(Icons.record_voice_over_rounded),
            label: 'Sermons',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note_rounded),
            label: 'Cantiques',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Bible',
          ),
          NavigationDestination(
            icon: Icon(Icons.church_outlined),
            selectedIcon: Icon(Icons.church_rounded),
            label: 'Église',
          ),
        ],
      ),
    );
  }
}
