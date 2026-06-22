import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../providers/auth_provider.dart';

class DeveloperDashboardScreen extends ConsumerWidget {
  const DeveloperDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('SUPER ADMIN', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2.0)),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrow_left),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.log_out, color: Colors.redAccent),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Developer Overview',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have full override access. Bypassing standard Role-Based Access Controls.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            
            // Stats Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 2.5,
              children: [
                _buildStatCard('Total Users', '1,204', LucideIcons.users),
                _buildStatCard('Active Sites', '842', LucideIcons.globe),
                _buildStatCard('API Health', '99.9%', LucideIcons.activity),
                _buildStatCard('AI Tokens', '2.4M', LucideIcons.bot),
              ],
            ),
            
            const SizedBox(height: 48),
            const Text('System Tools', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            GlassCard(
              padding: const EdgeInsets.all(0),
              child: Column(
                children: [
                  _buildToolTile(context, 'Bypass RLS (View All Users)', LucideIcons.key, Colors.orange),
                  const Divider(color: Colors.white10, height: 1),
                  _buildToolTile(context, 'Force Cache Invalidation', LucideIcons.refresh_cw, Colors.blue),
                  const Divider(color: Colors.white10, height: 1),
                  _buildToolTile(context, 'Trigger AI Webhooks', LucideIcons.zap, AppColors.primary),
                  const Divider(color: Colors.white10, height: 1),
                  _buildToolTile(context, 'Enter CRM Sandbox', LucideIcons.database, Colors.green, onTap: () => context.go('/crm')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildToolTile(BuildContext context, String title, IconData icon, Color color, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(LucideIcons.chevron_right, size: 16, color: AppColors.textDim),
      onTap: onTap ?? () {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tool activated'), backgroundColor: AppColors.primary));
      },
    );
  }
}
