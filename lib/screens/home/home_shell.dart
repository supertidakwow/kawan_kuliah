import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/navigation/app_bottom_bar.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.pageBg,
      body: navigationShell,
      bottomNavigationBar: AppBottomBar(
        index: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      ),
    );
  }
}
