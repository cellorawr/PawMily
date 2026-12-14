import 'package:flutter/material.dart';

import '../../../core/widgets/paw_bottom_nav.dart';
import '../../article/screens/article_screen.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../profile/screens/profile_screen.dart';

/// Kerangka utama dengan bottom navigation: Home, Article, Like, Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static const String routeName = '/home';

  /// Tab yang aktif (0 Home, 1 Article, 2 Like, 3 Profile). Layar lain yang
  /// menampilkan bottom nav sendiri (mis. detail artikel) mengubah nilai ini.
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    MainShell.tab.value = 0; // selalu mulai dari Home
    MainShell.tab.addListener(_onTab);
  }

  @override
  void dispose() {
    MainShell.tab.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: IndexedStack(
        index: MainShell.tab.value,
        children: const [
          HomeScreen(),
          ArticleScreen(),
          FavoritesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: PawBottomNav(
        currentIndex: MainShell.tab.value,
        onTap: (i) => MainShell.tab.value = i,
      ),
    );
  }
}
