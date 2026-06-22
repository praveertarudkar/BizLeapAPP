import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/glass_card.dart';
import '../widgets/main_sidebar.dart';
import 'package:flutter/services.dart';
import '../widgets/responsive_layout.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';
import '../widgets/custom_toast.dart';
import 'crm_controller.dart';
import '../widgets/premium_button.dart';
import '../widgets/main_bottom_nav_bar.dart';

class CRMScreen extends ConsumerWidget {
  const CRMScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(crmProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Lead Intelligence', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
        bottomNavigationBar: isMobile ? const MainBottomNavBar() : null,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMobile) Animate(child: const MainSidebar())
                .fadeIn(duration: MotionConstants.slow)
                .slideX(begin: -0.05, curve: MotionConstants.premiumCurve),
            Expanded(
              child: state.isLoading && state.contacts.isEmpty 
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : RefreshIndicator(
                    onRefresh: () => ref.read(crmProvider.notifier).refreshData(),
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isMobile) ...[
                            Animate(child: _buildHeader(context, isMobile))
                                .fadeIn(duration: MotionConstants.slow)
                                .slideY(begin: -0.1, curve: MotionConstants.premiumCurve),
                            const SizedBox(height: 32),
                          ],
                          if (state.leadInsight.isNotEmpty) ...[
                            Animate(child: _buildAIInsightPanel(state))
                                .fadeIn()
                                .scale(begin: const Offset(0.95, 0.95), curve: MotionConstants.premiumCurve),
                            const SizedBox(height: 32),
                          ],
                          Animate(child: _buildPipeline(context, ref, state))
                              .fadeIn(delay: 200.ms, duration: MotionConstants.slow),
                        ],
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isSmall = constraints.maxWidth < 600;
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          runSpacing: 20,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lead Management', 
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  )
                ),
                Text(
                  'Track and convert high-value opportunities.', 
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondary : Colors.black54,
                    fontSize: isSmall ? 14 : 16,
                    fontWeight: FontWeight.w500,
                  )
                ),
              ],
            ),
            PremiumButton(
              onPressed: () => _showAddLeadDialog(context),
              width: isSmall ? double.infinity : null,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.user_plus, size: 18),
                  SizedBox(width: 12),
                  Text('Add New Lead'),
                ],
              ),
            ),
          ],
        );
      }
    );
  }

  void _showAddLeadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddLeadDialog(),
    );
  }

  Widget _buildAIInsightPanel(CRMState state) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Row(
        children: [
          Animate(onPlay: (c) => c.repeat(), child: const Icon(LucideIcons.sparkles, color: AppColors.primary, size: 24))
              .shimmer(duration: 2.seconds),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Lead Intelligence', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.5)),
                const SizedBox(height: 6),
                Text(
                  state.leadInsight, 
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5, fontWeight: FontWeight.w500)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipeline(BuildContext context, WidgetRef ref, CRMState state) {
    final stages = ['Lead', 'Negotiation', 'Won', 'Lost'];
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: stages.asMap().entries.map((entry) {
          final index = entry.key;
          final stage = entry.value;
          final dealsForStage = state.deals.where((d) => d['stage'] == stage).toList();
          
          return Padding(
            padding: EdgeInsets.only(right: index == stages.length - 1 ? 0 : 24),
            child: _buildPipelineColumn(ref, stage, dealsForStage, index),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPipelineColumn(WidgetRef ref, String title, List<Map<String, dynamic>> deals, int colIndex) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return DragTarget<Map<String, dynamic>>(
        onWillAcceptWithDetails: (details) => details.data['stage'] != title,
        onAcceptWithDetails: (details) {
          ref.read(crmProvider.notifier).updateDealStage(details.data['id'].toString(), title);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          
          return Container(
            width: 320,
            decoration: isHovering 
              ? BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                )
              : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Animate(
                  child: Row(
                    children: [
                      Text(title, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5)),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05), 
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
                        ),
                        child: Text(
                          deals.length.toString(), 
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)
                        ),
                      ),
                    ],
                  ),
                ).fadeIn(delay: (colIndex * 100).ms).slideX(begin: 0.1, curve: MotionConstants.premiumCurve),
                const SizedBox(height: 24),
                deals.isEmpty 
                  ? Container(
                      height: 120,
                      width: 320,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
                        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(child: Text('Drop deals here', style: TextStyle(color: isDark ? AppColors.textDim : Colors.black54, fontSize: 13, fontWeight: FontWeight.w600))),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: deals.length,
                      itemBuilder: (context, index) {
                        final deal = deals[index];
                        return Draggable<Map<String, dynamic>>(
                          data: deal,
                          feedback: Material(
                            color: Colors.transparent,
                            child: SizedBox(
                              width: 320,
                              child: _DealCard(deal: deal, onTap: () {}),
                            ),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: _DealCard(deal: deal, onTap: () {}),
                          ),
                          child: Animate(
                            child: _DealCard(
                              deal: deal, 
                              onTap: () async {
                                HapticFeedback.lightImpact();
                                await ref.read(crmProvider.notifier).analyzeLead(deal['deal_name'] ?? 'Unknown');
                                if (context.mounted) {
                                  CustomToast.show(context, 'Smart Analysis Complete!');
                                }
                              }
                            ),
                          ).fadeIn(delay: (colIndex * 100 + index * 80).ms)
                           .slideY(begin: 0.1, curve: MotionConstants.premiumCurve),
                        );
                      },
                    ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _AddLeadDialog extends ConsumerStatefulWidget {
  const _AddLeadDialog();

  @override
  ConsumerState<_AddLeadDialog> createState() => _AddLeadDialogState();
}

class _AddLeadDialogState extends ConsumerState<_AddLeadDialog> {
  final _titleController = TextEditingController();
  final _valueController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        width: 500,
        padding: const EdgeInsets.all(36),
        animate: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add New Deal', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            Text('Register a new potential opportunity.', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondary : Colors.black54, fontSize: 14)),
            const SizedBox(height: 32),
            _buildTextField('DEAL NAME', 'e.g. Website Redesign', _titleController, LucideIcons.briefcase),
            const SizedBox(height: 20),
            _buildTextField('DEAL VALUE (\$)', 'e.g. 5000', _valueController, LucideIcons.dollar_sign),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textDim, fontWeight: FontWeight.w700))
                ),
                const SizedBox(width: 20),
                PremiumButton(
                  isLoading: _isSaving,
                  height: 50,
                  onPressed: () async {
                    if (_titleController.text.isNotEmpty) {
                      setState(() => _isSaving = true);
                      await ref.read(crmProvider.notifier).addNewDeal(
                        title: _titleController.text,
                        value: double.tryParse(_valueController.text) ?? 0,
                      );
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text('SAVE DEAL'),

                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().scale(begin: const Offset(0.9, 0.9), curve: MotionConstants.elasticCurve).fadeIn();
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, IconData icon) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 1.0)),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 15, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.3)),
              prefixIcon: Icon(icon, size: 18, color: isDark ? AppColors.textDim : Colors.black45),
              filled: true,
              fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
              contentPadding: const EdgeInsets.all(18),
            ),
          ),
        ],
      );
    });
  }
}

class _DealCard extends ConsumerWidget {
  final Map<String, dynamic> deal;
  final VoidCallback onTap;
  const _DealCard({required this.deal, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final value = deal['value'] ?? 0;
    
    // AI Score (Mock)
    final aiScore = ((deal['deal_name'] ?? 'A').hashCode % 40) + 60; // 60-99 range

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        onTap: onTap,
        animate: false,
        useHoverScale: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    deal['deal_name'] ?? 'Unknown Deal', 
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1), 
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    '\$${value.toString()}', 
                    style: const TextStyle(fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w900, letterSpacing: 0.5)
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(LucideIcons.sparkles, size: 14, color: isDark ? AppColors.textDim : Colors.black45),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI Match: $aiScore%', 
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textDim : Colors.black54, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                ref.read(crmProvider.notifier).analyzeLead(deal);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.bot, size: 14, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Smart Analyze', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

