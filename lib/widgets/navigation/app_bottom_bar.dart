import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _labels = ['Home', 'Mata Kuliah', 'Forum', 'Profile'];
  static const _icons = [Icons.home_outlined, Icons.calendar_month_outlined, Icons.chat_bubble_outline, Icons.person_outline];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: SizedBox(
        height: 74,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _labels.length;
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: index * itemWidth + itemWidth / 2 - 27,
                  child: Container(
                    width: 54,
                    height: 18,
                    decoration: BoxDecoration(
                      color: p.navBg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 64,
                  child: Container(
                    decoration: BoxDecoration(color: p.navBg, borderRadius: BorderRadius.circular(32)),
                    child: Row(
                      children: [
                        for (var i = 0; i < _labels.length; i++)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(32),
                              onTap: () => onTap(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _icons[i],
                                    size: 24,
                                    color: i == index ? Colors.white : Colors.white.withValues(alpha: 0.78),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _labels[i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: i == index ? FontWeight.w600 : FontWeight.w400,
                                      color: i == index ? Colors.white : Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                  if (_labels[i] == 'Forum')
                                    const Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text('Coming soon', style: TextStyle(fontSize: 10, color: Colors.white)),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
