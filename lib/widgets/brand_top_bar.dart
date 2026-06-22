import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_colors.dart';
import 'smart_notification_panel.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/theme_controller.dart';

class BrandTopBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;

  const BrandTopBar({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final isDark = themeState.themeMode == ThemeMode.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface, // Dynamic background
        border: const Border(
          top: BorderSide(
            color: AppColors.primary,
            width: 2.0,
          ),
          bottom: BorderSide(
            color: Colors.white10,
            width: 1.0,
          ),
        ),
        // Static shadow removed, moved to flutter_animate
      ),
      child: SafeArea(
        child: Row(
          children: [
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(LucideIcons.menu, color: isDark ? Colors.white : Colors.black87),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
            const SizedBox(width: 16),
            // BizLeap Logo
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                LucideIcons.trending_up,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            if (MediaQuery.of(context).size.width > 500) ...[
              const SizedBox(width: 12),
              Text(
                'BIZ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const Text(
                'LEAP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 24),
              Container(
                height: 24,
                width: 1,
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ],
            const SizedBox(width: 12),
            // Page Subtitle
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : Colors.black54,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            IconButton(
              icon: Icon(isDark ? LucideIcons.sun : LucideIcons.moon, color: isDark ? Colors.white70 : Colors.black87),
              onPressed: () {
                ref.read(themeProvider.notifier).toggleThemeMode(isDark); // If dark, switch to light (pass true)
              },
            ),
            IconButton(
              icon: Icon(LucideIcons.bell, color: isDark ? Colors.white70 : Colors.black87),
              onPressed: () => SmartNotificationPanel.show(context),
            ),
            const SizedBox(width: 16),
          ],
        ),
      ).animate(onPlay: (controller) => controller.repeat(reverse: true)).boxShadow(
        begin: BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 0),
        end: BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 35, spreadRadius: 2),
        duration: const Duration(seconds: 2),
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2); // +2 for the top border
}
