import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'neumorphic.dart';

class _NavTab {
  const _NavTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Navigasi bawah melayang bergaya kapsul (floating pill).
class FloatingPillNav extends StatelessWidget {
  const FloatingPillNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<_NavTab> _tabs = <_NavTab>[
    _NavTab(label: 'Beranda', icon: Icons.home_rounded),
    _NavTab(label: 'Booking', icon: Icons.calendar_month_rounded),
    _NavTab(label: 'Pasien', icon: Icons.pets_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(28, 0, 28, 16),
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.bgMain.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(35),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.shadowDark.withValues(alpha: 0.5),
              offset: const Offset(0, 12),
              blurRadius: 26,
              spreadRadius: -6,
            ),
          ],
        ),
        child: Row(
          children: List<Widget>.generate(_tabs.length, (int index) {
            final bool selected = navigationShell.currentIndex == index;
            final _NavTab tab = _tabs[index];
            return Expanded(
              child: Semantics(
                button: true,
                selected: selected,
                label: tab.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    height: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: selected ? 0 : 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: selected
                          ? neumorphicShadows(
                              depth: 3,
                              blur: 7,
                              darkAlpha: 0.35,
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          tab.icon,
                          size: 20,
                          color: selected
                              ? AppColors.white
                              : AppColors.textSecondary,
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          child: selected
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 7),
                                  child: Text(
                                    tab.label,
                                    style: AppTextStyles.badge.copyWith(
                                      color: AppColors.white,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
