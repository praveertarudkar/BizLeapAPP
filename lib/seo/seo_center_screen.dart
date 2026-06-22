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
import 'seo_controller.dart';
import '../widgets/premium_button.dart';

class SEOCenterScreen extends ConsumerStatefulWidget {
  const SEOCenterScreen({super.key});

  @override
  ConsumerState<SEOCenterScreen> createState() => _SEOCenterScreenState();
}

class _SEOCenterScreenState extends ConsumerState<SEOCenterScreen> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(seoProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('SEO Intelligence', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
                      const Text('SEO Center', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                      const SizedBox(height: 8),
                      Text('Real-time technical audit and keyword intelligence.', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondary : Colors.black54, fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 40),
                    ],
                    
                    Animate(child: _buildSearchBox(state))
                        .fadeIn(duration: MotionConstants.medium)
                        .scale(begin: const Offset(0.98, 0.98), curve: MotionConstants.premiumCurve),
                    
                    const SizedBox(height: 32),
                    if (state.lastAuditResult != null) ...[
                      Animate(child: const Text('Audit Analysis', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5))).fadeIn(),
                      const SizedBox(height: 16),
                      Animate(
                        child: GlassCard(
                          padding: const EdgeInsets.all(32),
                          child: Text(state.lastAuditResult!, style: TextStyle(fontSize: 16, height: 1.7, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500)),
                        ),
                      ).fadeIn().slideY(begin: 0.1, curve: MotionConstants.premiumCurve),
                      const SizedBox(height: 40),
                    ],

                    Animate(child: _buildAuditResultsGrid(isMobile))
                        .fadeIn(delay: 200.ms, duration: MotionConstants.slow)
                        .slideY(begin: 0.05, curve: MotionConstants.premiumCurve),
                    
                    if (state.history.isNotEmpty) ...[
                      const SizedBox(height: 60),
                      const Text('Technical History', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      const SizedBox(height: 24),
                      _buildHistoryList(state),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox(SeoState state) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return GlassCard(
        padding: const EdgeInsets.all(28),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _urlController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'Enter website URL (e.g., https://bizleap.in)',
                  hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.3)),
                  prefixIcon: Icon(LucideIcons.globe, size: 20, color: isDark ? AppColors.primary : Colors.black54),
                  filled: true,
                  fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(22),
                ),
              ),
            ),
          const SizedBox(width: 20),
          PremiumButton(
            onPressed: state.isLoading ? null : () => ref.read(seoProvider.notifier).performAudit(_urlController.text),
            isLoading: state.isLoading,
            height: 64,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.search, size: 18),
                SizedBox(width: 12),
                Text('Audit Website'),
              ],
            ),
          ),
        ],
      ),
      );
    });
  }

  Widget _buildAuditResultsGrid(bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isSmall = constraints.maxWidth < 600;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isSmall ? 2 : 4,
          mainAxisSpacing: 24,
          crossAxisSpacing: 24,
          childAspectRatio: isSmall ? 0.75 : 1.15,
          children: [
            _AuditScoreCard(label: 'Global Rank', score: 85, color: AppColors.success, icon: LucideIcons.trophy, delay: 100.ms),
            _AuditScoreCard(label: 'Performance', score: 92, color: AppColors.primary, icon: LucideIcons.zap, delay: 200.ms),
            _AuditScoreCard(label: 'Security', score: 78, color: AppColors.warning, icon: LucideIcons.shield_check, delay: 300.ms),
            _AuditScoreCard(label: 'Mobile UX', score: 88, color: AppColors.accent, icon: LucideIcons.smartphone, delay: 400.ms),
          ],
        );
      }
    );
  }

  Widget _buildHistoryList(SeoState state) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.history.length,
      itemBuilder: (context, index) {
        final audit = state.history[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            animate: false,
            useHoverScale: true,
            onTap: () => setState(() => _urlController.text = audit['website_url'] ?? ''),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(LucideIcons.activity, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(audit['website_url'] ?? 'Unknown', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Score: ${audit['overall_score']}% • Audit Date: ${audit['created_at'].toString().split('T').first}', style: TextStyle(color: isDark ? AppColors.textDim : Colors.black54, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevron_right, size: 16, color: AppColors.textDim),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05);
      },
    );
    });
  }
}

class _AuditScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final Color color;
  final IconData icon;
  final Duration delay;

  const _AuditScoreCard({required this.label, required this.score, required this.color, required this.icon, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Animate(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        animate: false,
        useHoverScale: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 56,
              width: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.1),
                  ),
                  Center(child: Icon(icon, color: color, size: 20)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('$score%', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(
              label, 
              style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondary : Colors.black54, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.1),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ).fadeIn(delay: delay, duration: MotionConstants.medium).slideY(begin: 0.1, curve: MotionConstants.premiumCurve);
  }
}
