import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';

class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Animate(
      child: BottomNavigationBar(
        currentIndex: _getCurrentIndex(context),
        onTap: (index) {
          switch (index) {
            case 0: 
              context.go('/'); 
              break;
            case 1: 
              context.go('/studio'); 
              break;
            case 2: 
              context.go('/crm'); 
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.layout_dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.sparkles), label: 'Studio'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.users), label: 'CRM'),
        ],
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textDim,
        backgroundColor: AppColors.surface,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
    ).slideY(begin: 1.0, duration: MotionConstants.medium, curve: MotionConstants.premiumCurve);
  }

  int _getCurrentIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location == '/') return 0;
    if (location == '/studio') return 1;
    if (location == '/crm') return 2;
    return 0;
  }
}
