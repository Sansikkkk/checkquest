import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _tabs = [
    _TabItem(icon: '🏠', label: 'BASE',    path: '/home'),
    _TabItem(icon: '📷', label: 'SCAN',    path: '/scan'),
    _TabItem(icon: '📊', label: 'INTEL',   path: '/stats'),
    _TabItem(icon: '🎮', label: 'PROFILE', path: '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.offWhite.withOpacity(0.96),
          border: const Border(top: BorderSide(color: AppColors.line, width: 1.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: _tabs.map((tab) {
              final isActive = location.startsWith(tab.path);
              return Expanded(
                child: _BottomNavItem(
                  tab: tab,
                  isActive: isActive,
                  onTap: () => context.go(tab.path),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final String icon;
  final String label;
  final String path;
  const _TabItem({required this.icon, required this.label, required this.path});
}

class _BottomNavItem extends StatelessWidget {
  final _TabItem tab;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.tab,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // Top accent line
          if (isActive)
            Positioned(
              top: 0, left: 16, right: 16,
              child: Container(height: 2, color: AppColors.accent),
            ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tab.icon, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  tab.label,
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    letterSpacing: 1,
                    color: isActive ? AppColors.accent : AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
