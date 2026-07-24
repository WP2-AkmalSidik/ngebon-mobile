import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'package:money_note/core/theme/app_colors.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final currentIndex = _calculateSelectedIndex(context);
    
    return Scaffold(
      extendBody: true, // Allows body to go under the transparent part of nav bar
      body: child,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 24.0, left: 24, right: 24),
        child: ClipPath(
          clipper: _NavClipper(),
          child: CurvedNavigationBar(
            index: currentIndex,
            height: 65,
            backgroundColor: Colors.transparent, // Transparan agar terlihat melayang (floating)
            color: AppColors.surface, // Warna utama bar (mengikuti tema gelap)
            buttonBackgroundColor: AppColors.primary, // Lingkaran active (Emerald Green)
            animationDuration: const Duration(milliseconds: 300),
            onTap: (index) => _onItemTapped(index, context),
            items: [
              Icon(
                currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined, 
                color: currentIndex == 0 ? Colors.white : AppColors.textSecondary,
                size: 28,
              ),
              Icon(
                currentIndex == 1 ? Icons.receipt_long_rounded : Icons.receipt_long_outlined, 
                color: currentIndex == 1 ? Colors.white : AppColors.textSecondary,
                size: 28,
              ),
              Icon(
                currentIndex == 2 ? Icons.person_rounded : Icons.person_outline, 
                color: currentIndex == 2 ? Colors.white : AppColors.textSecondary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/transactions')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/transactions');
        break;
      case 2:
        context.go('/profile');
        break;
    }
  }
}

class _NavClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 32);
    // Top-left corner
    path.arcToPoint(const Offset(32, 0), radius: const Radius.circular(32), clockwise: true);
    // Extend upwards for the middle section to allow overflow of the active circle
    path.lineTo(32, -100);
    path.lineTo(size.width - 32, -100);
    path.lineTo(size.width - 32, 0);
    // Top-right corner
    path.arcToPoint(Offset(size.width, 32), radius: const Radius.circular(32), clockwise: true);
    // Right edge
    path.lineTo(size.width, size.height - 32);
    // Bottom-right corner
    path.arcToPoint(Offset(size.width - 32, size.height), radius: const Radius.circular(32), clockwise: true);
    // Bottom edge
    path.lineTo(32, size.height);
    // Bottom-left corner
    path.arcToPoint(Offset(0, size.height - 32), radius: const Radius.circular(32), clockwise: true);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
