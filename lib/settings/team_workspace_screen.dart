import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/glass_card.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/responsive_layout.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';
import 'team_controller.dart';
import '../widgets/premium_button.dart';

class TeamWorkspaceScreen extends ConsumerWidget {
  const TeamWorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(teamProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Team Sync', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
            if (!isMobile) Animate(child: const MainSidebar())
                .fadeIn(duration: MotionConstants.slow)
                .slideX(begin: -0.05, curve: MotionConstants.premiumCurve),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 20.0 : 40.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isMobile) ...[
                      const Text('Team Workspace', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                      const SizedBox(height: 8),
                      const Text('Coordinate high-impact operations with your neural team.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 40),
                    ],
                    
                    _buildHeader(ref, state).animate().fadeIn().slideY(begin: -0.1),
                    const SizedBox(height: 32),
                    
                    if (state.taskSuggestion.isNotEmpty) ...[
                      _buildAISuggestionPanel(state).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
                      const SizedBox(height: 32),
                    ],

                    Animate(child: _buildOverviewCards())
                        .fadeIn(delay: 200.ms, duration: MotionConstants.slow)
                        .slideY(begin: 0.05, curve: MotionConstants.premiumCurve),
                    
                    const SizedBox(height: 32),
                    _buildMainSection(context, state),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(WidgetRef ref, TeamState state) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 20,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Operational Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            Text('Offline mode active.', style: TextStyle(color: AppColors.success, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PremiumButton(
              height: 50,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              foregroundColor: Colors.white,
              onPressed: state.isLoading ? null : () => ref.read(teamProvider.notifier).suggestTasks("Global OS Expansion"),
              child: const Row(
                children: [
                  Icon(LucideIcons.sparkles, size: 16),
                  SizedBox(width: 10),
                  Text('AI STRATEGY', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            PremiumButton(
              height: 50,
              onPressed: () => ref.read(teamProvider.notifier).createProject("New Operation", "Alpha Team"),
              child: const Row(
                children: [
                  Icon(LucideIcons.plus, size: 16),
                  SizedBox(width: 10),
                  Text('NEW PROJECT', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAISuggestionPanel(TeamState state) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.brain_circuit, color: AppColors.primary, size: 20),
              SizedBox(width: 12),
              Text('NEURAL RECOMMENDATIONS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.0, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 16),
          Text(state.taskSuggestion, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildOverviewCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isSmall = constraints.maxWidth < 600;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isSmall ? 2 : 4,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: isSmall ? 1.4 : 2.0,
          children: [
            _buildMiniCard('Active Tasks', '12', LucideIcons.circle_check),
            _buildMiniCard('Latency', '0ms', LucideIcons.zap),
            _buildMiniCard('Network', 'Offline', LucideIcons.globe),
            _buildMiniCard('Efficiency', '100%', LucideIcons.activity),
          ],
        );
      }
    );
  }

  Widget _buildMiniCard(String label, String value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      animate: false,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textDim, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainSection(BuildContext context, TeamState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildTaskBoard(state)),
              const SizedBox(width: 24),
              Expanded(child: _buildTeamList()),
            ],
          );
        } else {
          return Column(
            children: [
              _buildTaskBoard(state),
              const SizedBox(height: 24),
              _buildTeamList(),
            ],
          );
        }
      }
    );
  }

  Widget _buildTaskBoard(TeamState state) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      animate: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Operations', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          const SizedBox(height: 28),
          if (state.projects.isEmpty)
            Center(child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Text('No active projects', style: TextStyle(color: AppColors.textDim)),
            ))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.projects.length,
              itemBuilder: (context, index) => _buildProjectItem(state.projects[index], index),
            ),
        ],
      ),
    );
  }

  Widget _buildProjectItem(Map<String, dynamic> project, int index) {
    final double progress = (project['progress'] ?? 0.0) as double;
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(project['name'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress, 
              backgroundColor: Colors.white.withValues(alpha: 0.05), 
              color: AppColors.primary, 
              minHeight: 6
            ),
          ),
          const SizedBox(height: 10),
          Text(project['team_name']?.toString().toUpperCase() ?? 'GENERAL', style: const TextStyle(fontSize: 10, color: AppColors.textDim, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.05);
  }

  Widget _buildTeamList() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      animate: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Neural Nodes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          const SizedBox(height: 28),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) => _MemberItem(index: index).animate().fadeIn(delay: (index * 100).ms),
          ),
        ],
      ),
    );
  }
}

class _MemberItem extends StatelessWidget {
  final int index;
  const _MemberItem({required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22, 
            backgroundColor: Colors.white.withValues(alpha: 0.05), 
            child: const Icon(LucideIcons.user, size: 20, color: AppColors.primary)
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Operator #042', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text('Active Node', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.success, 
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.4), blurRadius: 6)],
            ),
          ),
        ],
      ),
    );
  }
}
