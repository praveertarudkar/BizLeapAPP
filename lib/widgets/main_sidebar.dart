import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';
import 'smart_notification_panel.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class MainSidebar extends ConsumerWidget {
  const MainSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 280,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(color: isDark ? Colors.white10 : Colors.black12, width: 1),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context).animate().fadeIn(delay: 100.ms).slideY(begin: -0.1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
                _SidebarItem(
                  icon: LucideIcons.layout_dashboard,
                  label: 'Dashboard',
                  isActive: GoRouterState.of(context).uri.toString() == '/',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/');
                  },
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.bell,
                  label: 'Notifications',
                  isActive: false,
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    SmartNotificationPanel.show(context);
                  },
                ).animate().fadeIn(delay: 220.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.sparkles,
                  label: 'AI Content Studio',
                  isActive: GoRouterState.of(context).uri.toString() == '/studio',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/studio');
                  },
                ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.share_2,
                  label: 'Social Automation',
                  isActive: GoRouterState.of(context).uri.toString() == '/social',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/social');
                  },
                ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.palette,
                  label: 'AI Graphic Designer',
                  isActive: GoRouterState.of(context).uri.toString() == '/graphic-designer',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/graphic-designer');
                  },
                ).animate().fadeIn(delay: 350.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.video,
                  label: 'AI Video Creator',
                  isActive: GoRouterState.of(context).uri.toString() == '/video-creator',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/video-creator');
                  },
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.users,
                  label: 'CRM',
                  isActive: GoRouterState.of(context).uri.toString() == '/crm',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/crm');
                  },
                ).animate().fadeIn(delay: 450.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.search,
                  label: 'SEO Center',
                  isActive: GoRouterState.of(context).uri.toString() == '/seo',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/seo');
                  },
                ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.globe,
                  label: 'Website Builder',
                  isActive: GoRouterState.of(context).uri.toString() == '/website-builder',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/website-builder');
                  },
                ).animate().fadeIn(delay: 550.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: LucideIcons.message_square,
                  label: 'AI Chatbots',
                  isActive: GoRouterState.of(context).uri.toString() == '/chatbot',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/chatbot');
                  },
                ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),
                _SidebarItem(
                  icon: Icons.group,
                  label: 'Team Workspace',
                  isActive: GoRouterState.of(context).uri.toString() == '/team',
                  onTap: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/team');
                  },
                ).animate().fadeIn(delay: 650.ms).slideX(begin: -0.1),
              ],
            ),
          ),
          // Upgrade Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                  context.go('/upgrade');
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFFE2B8FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.zap, color: Colors.black, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Upgrade to Pro',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 750.ms).slideY(begin: 0.1),
          _buildFooter(context, ref).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(LucideIcons.trending_up, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                fontFamily: 'Plus Jakarta Sans',
              ),
              children: [
                TextSpan(text: 'BIZ', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                const TextSpan(text: 'LEAP', style: TextStyle(color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = GoRouterState.of(context).uri.toString();
    final isSettings = location == '/settings';
    
    final user = ref.watch(authProvider).user;
    final isGuest = user?.isGuest ?? false;
    final userName = isGuest ? 'Guest User' : (user?.fullName ?? 'User');
    final userInitials = isGuest 
        ? 'GU' 
        : (userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : 'U');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary,
            child: Text(userInitials, style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  userName, 
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  isGuest ? 'Guest Mode' : 'Premium Plan', 
                  style: TextStyle(fontSize: 11, color: isDark ? AppColors.textDim : Colors.black54, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    LucideIcons.settings, 
                    size: 20, 
                    color: isSettings ? AppColors.primary : (isDark ? AppColors.textDim : Colors.black54)
                  ),
                  onPressed: () {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    context.go('/settings');
                  },
                ),
                IconButton(
                  icon: Icon(
                    LucideIcons.log_out, 
                    size: 20, 
                    color: isDark ? AppColors.textDim : Colors.black54
                  ),
                  onPressed: () async {
                    if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
                    await ref.read(authProvider.notifier).logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          offset: _isHovered ? const Offset(0.05, 0) : Offset.zero,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            scale: _isHovered ? 1.03 : 1.0,
            child: Material(
              color: widget.isActive 
                  ? AppColors.primary.withValues(alpha: 0.15) 
                  : (_isHovered ? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)) : Colors.transparent),
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: widget.onTap,
            dense: true,
            visualDensity: VisualDensity.compact,
            leading: Icon(
              widget.icon,
              size: 20,
              color: widget.isActive ? AppColors.primary : (isDark ? AppColors.textSecondary : Colors.black54),
            ),
            title: Text(
              widget.label,
              style: TextStyle(
                color: widget.isActive ? (isDark ? Colors.white : Colors.black) : (isDark ? AppColors.textSecondary : Colors.black87),
                fontWeight: widget.isActive ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14,
                letterSpacing: 0.2,
              ),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
        ),
      ),
    );
  }
}
