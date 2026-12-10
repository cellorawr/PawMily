import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/widgets/paw_bottom_nav.dart';
import '../../article/screens/article_screen.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../home/screens/home_screen.dart';

/// Kerangka utama dengan bottom navigation. Tab selain Home masih placeholder.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static const String routeName = '/home';

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          ArticleScreen(),
          FavoritesScreen(),
          _ComingSoon('Profile'),
        ],
      ),
      bottomNavigationBar: PawBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title segera hadir',
        style: AppText.inter(context, 16, weight: FontWeight.w600),
      ),
    );
  }
}
