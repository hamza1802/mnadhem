import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/color_tokens.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: ColorTokens.surface,
              border: Border(
                right: BorderSide(color: ColorTokens.border, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo & App Name
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/logo.svg',
                      width: 32,
                      height: 32,
                      colorFilter: const ColorFilter.mode(ColorTokens.primary, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'mnadhem',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 0, height: 40),
                // Sidebar Navigation items
                _buildNavItem(0, 'Dashboard', Icons.grid_view_outlined, theme),
                const SizedBox(height: 8),
                _buildNavItem(1, 'Categories', Icons.category_outlined, theme),
                const SizedBox(height: 8),
                _buildNavItem(2, 'Reports', Icons.bar_chart_outlined, theme),
                const Spacer(),
                Text(
                  'v1.0.0 • Local Only',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          // Main content area
          Expanded(
            child: Container(
              color: ColorTokens.background,
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  switchInCurve: Curves.easeOutQuart,
                  switchOutCurve: Curves.easeInQuart,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.01, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: widget.child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon, ThemeData theme) {
    final isSelected = widget.currentIndex == index;
    
    return GestureDetector(
      onTap: () => widget.onTabSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuart,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? ColorTokens.divider : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? ColorTokens.primary : ColorTokens.textMuted,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 14,
                color: isSelected ? ColorTokens.textMain : ColorTokens.textMuted,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
