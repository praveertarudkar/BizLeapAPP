import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/glass_card.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          leading: IconButton(
            icon: const Icon(LucideIcons.arrow_left),
            onPressed: () => context.go('/'),
          ),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(LucideIcons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],
        ) : null,
        drawer: isMobile ? const Drawer(child: MainSidebar()) : null,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMobile) const MainSidebar(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  bool isSmall = constraints.maxWidth < 600;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(isSmall ? 20.0 : 40.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isMobile) ...[
                          const Text('Settings', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                          const SizedBox(height: 8),
                          const Text('Manage your account and platform preferences.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 40),
                        ],
                        
                        _buildSection('Account Settings', [
                          _buildSettingItem(
                            LucideIcons.user, 
                            'Profile Information', 
                            'User Profile',
                            onTap: () => context.push('/settings/profile'),
                          ),
                          _buildSettingItem(
                            LucideIcons.mail, 
                            'Email Notifications', 
                            'Manage your communication preferences',
                            onTap: () => context.push('/settings/notifications'),
                          ),
                          _buildSettingItem(
                            LucideIcons.lock, 
                            'Password & Security', 
                            'Manage your security settings',
                            onTap: () => context.push('/settings/security'),
                          ),
                        ]),
                        
                        const SizedBox(height: 32),
                        _buildSection('Appearance & Theme', [
                          _buildThemeToggle(ref),
                          _buildGlassSlider(ref),
                        ]),

                        const SizedBox(height: 32),
                        _buildSection('Workspace & Branding', [
                          _buildSettingItem(
                            LucideIcons.palette, 
                            'Brand Kit & Styling', 
                            'Manage brand colors, logo, and tone of voice',
                            onTap: () => context.push('/settings/brand_kit'),
                          ),
                          _buildSettingItem(
                            LucideIcons.users, 
                            'Team Management', 
                            'Invite members and manage roles',
                            onTap: () => context.push('/team'),
                          ),
                        ]),

                        const SizedBox(height: 32),
                        _buildSection('AI & System', [
                          _buildSettingItem(
                            LucideIcons.sparkles, 
                            'Gemini AI Model', 
                            '1.5 Flash (Optimized for speed)',
                            onTap: () => context.push('/settings/ai_model'),
                          ),
                          _buildSettingItem(
                            LucideIcons.database, 
                            'System Status', 
                            'Offline mode active',
                            onTap: () => context.push('/settings/system_status'),
                          ),
                        ]),
                        const SizedBox(height: 32),
                        _buildSection('Session', [
                          _buildSettingItem(
                            LucideIcons.log_out, 
                            'Log Out', 
                            'Securely terminate your current session',
                            isDestructive: true,
                            onTap: () => context.go('/login'),
                          ),
                        ]),
                      ],
                    ),
                  );
                }
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(8),
          animate: false,
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle, {bool isDestructive = false, VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (isDestructive ? Colors.redAccent : AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDestructive ? Colors.redAccent : AppColors.primary, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: isDestructive ? Colors.redAccent : Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textDim, fontWeight: FontWeight.w500)),
      trailing: isDestructive ? null : const Icon(LucideIcons.chevron_right, size: 16, color: AppColors.textDim),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: onTap,
    );
  }

  Widget _buildThemeToggle(WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final isLight = themeState.themeMode == ThemeMode.light;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(isLight ? LucideIcons.sun : LucideIcons.moon, color: AppColors.primary, size: 20),
      ),
      title: const Text('Light Mode', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
      subtitle: const Text('Toggle between dark and light UI', style: TextStyle(fontSize: 12, color: AppColors.textDim, fontWeight: FontWeight.w500)),
      trailing: Switch(
        value: isLight,
        activeColor: AppColors.primary,
        onChanged: (val) => ref.read(themeProvider.notifier).toggleThemeMode(val),
      ),
    );
  }

  Widget _buildGlassSlider(WidgetRef ref) {
    final themeState = ref.watch(themeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Glassmorphism Intensity', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Adjust the blur effect on cards', style: TextStyle(fontSize: 12, color: AppColors.textDim, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(LucideIcons.droplet, size: 16, color: AppColors.textDim),
              Expanded(
                child: Slider(
                  value: themeState.glassIntensity,
                  min: 0.0,
                  max: 2.0,
                  activeColor: AppColors.primary,
                  inactiveColor: Colors.white12,
                  onChanged: (val) => ref.read(themeProvider.notifier).setGlassIntensity(val),
                ),
              ),
              const Icon(LucideIcons.droplets, size: 16, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}
