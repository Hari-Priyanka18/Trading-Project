import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../screens/main_navigation_shell.dart';

/// Uniform Bottom Navigation Bar Footer matching Home Dashboard across the entire application:
/// 5 Tabs: Home (0), Market (1), Trade (2), Portfolio (3), More (4)
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTabTapped;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTabTapped,
  });

  void _handleTap(BuildContext context, int index) {
    if (onTabTapped != null) {
      onTabTapped!(index);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => MainNavigationShell(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
        border: const Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, 0, Icons.home_rounded, 'Home'),
              _buildNavItem(context, 1, Icons.bar_chart_rounded, 'Market'),
              _buildNavItem(context, 2, Icons.swap_horiz_rounded, 'Trade'),
              _buildNavItem(context, 3, Icons.pie_chart_outline_rounded, 'Portfolio'),
              _buildNavItem(context, 4, Icons.more_horiz_rounded, 'More'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primaryBlue : AppColors.textMuted;

    return InkWell(
      onTap: () => _handleTap(context, index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
