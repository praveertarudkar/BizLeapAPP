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
import 'website_builder_controller.dart';
import '../widgets/premium_button.dart';

class WebsiteBuilderScreen extends ConsumerStatefulWidget {
  const WebsiteBuilderScreen({super.key});

  @override
  ConsumerState<WebsiteBuilderScreen> createState() => _WebsiteBuilderScreenState();
}

class _WebsiteBuilderScreenState extends ConsumerState<WebsiteBuilderScreen> {
  final TextEditingController _businessController = TextEditingController();
  bool _isMobilePreview = false;

  @override
  void dispose() {
    _businessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(websiteProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Site Engine', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
            
            // Left Pane: Editor & Settings
            if (!isMobile)
              Container(
                width: 400,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? AppColors.surface : Colors.white,
                  border: Border(right: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI Site Builder', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                      const SizedBox(height: 8),
                      const Text('Deploy high-converting landing pages instantly.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 40),
                      
                      _buildConfigPanel(state),

                      if (state.userWebsites.isNotEmpty) ...[
                        const SizedBox(height: 60),
                        const Text('Published Sites', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        _buildSitesList(state),
                      ],
                    ],
                  ),
                ),
              ),

            // Main Content Area: Live Preview
            Expanded(
              child: Container(
                color: Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.2) : Colors.grey.shade100,
                child: isMobile 
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildConfigPanel(state),
                          const SizedBox(height: 24),
                          _buildLivePreview(state, true),
                          const SizedBox(height: 24),
                          _buildSitesList(state),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          _buildPreviewToolbar(),
                          const SizedBox(height: 24),
                          Expanded(
                            child: Center(
                              child: Animate(
                                key: ValueKey(_isMobilePreview),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: MotionConstants.premiumCurve,
                                  width: _isMobilePreview ? 375 : double.infinity,
                                  child: _buildLivePreview(state, _isMobilePreview),
                                ),
                              ).scale(begin: const Offset(0.95, 0.95)),
                            ),
                          ),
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

  Widget _buildPreviewToolbar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDeviceToggle(LucideIcons.monitor, false, isDark),
          const SizedBox(width: 8),
          _buildDeviceToggle(LucideIcons.smartphone, true, isDark),
        ],
      ),
    );
  }

  Widget _buildDeviceToggle(IconData icon, bool isMobileMode, bool isDark) {
    final isSelected = _isMobilePreview == isMobileMode;
    return InkWell(
      onTap: () => setState(() => _isMobilePreview = isMobileMode),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: isSelected ? AppColors.primary : (isDark ? AppColors.textDim : Colors.black54)),
      ),
    );
  }

  Widget _buildConfigPanel(WebsiteState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('BUSINESS CONTEXT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        TextField(
          controller: _businessController,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'e.g. Luxury Real Estate',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
            prefixIcon: const Icon(LucideIcons.briefcase, size: 18, color: AppColors.primary),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 24),
        PremiumButton(
          onPressed: state.isLoading ? null : () => ref.read(websiteProvider.notifier).generateCopy(_businessController.text),
          isLoading: state.isLoading,
          width: double.infinity,
          height: 54,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.sparkles, size: 18),
              SizedBox(width: 10),
              Text('GENERATE COPY'),
            ],
          ),
        ),
        const SizedBox(height: 40),
        const Text('BUILDER COMPONENTS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        _buildDraggableBlock('Hero Section', 'hero', LucideIcons.layout_template),
        const SizedBox(height: 12),
        _buildDraggableBlock('Features Grid', 'features', LucideIcons.layout_grid),
        const SizedBox(height: 12),
        _buildDraggableBlock('Testimonial', 'testimonial', LucideIcons.message_square),
        const SizedBox(height: 12),
        _buildDraggableBlock('Call to Action', 'cta', LucideIcons.mouse_pointer_click),
      ],
    );
  }

  Widget _buildDraggableBlock(String label, String type, IconData icon) {
    return Draggable<String>(
      data: type,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.black87),
              const SizedBox(width: 12),
              Text(label, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(LucideIcons.grip_vertical, color: AppColors.textDim, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLivePreview(WebsiteState state, bool isMobile) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.surface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 1),
      ),
      child: Column(
        children: [
          // Browser Chrome
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.02) : Colors.grey.shade50,
              border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            ),
            child: Row(
              children: [
                Row(
                  children: [
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.lock, size: 10, color: AppColors.textDim),
                        const SizedBox(width: 6),
                        Text('preview.bizleap.io/${_businessController.text.toLowerCase().replaceAll(' ', '-')}', style: const TextStyle(fontSize: 11, color: AppColors.textDim, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 44), // balance left dots
              ],
            ),
          ),
          
          // Website Canvas (Drag Target)
          Expanded(
            child: DragTarget<String>(
              onAcceptWithDetails: (details) {
                ref.read(websiteProvider.notifier).addBlock(details.data);
              },
              builder: (context, candidateData, rejectedData) {
                final isHovering = candidateData.isNotEmpty;
                return Container(
                  width: double.infinity,
                  color: isHovering ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                  child: state.blocks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.layout_template, size: 64, color: AppColors.textDim.withValues(alpha: 0.5)),
                            const SizedBox(height: 16),
                            const Text('Drop components here', style: TextStyle(color: AppColors.textDim, fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: state.blocks.length + 1, // +1 for publish button
                        itemBuilder: (context, index) {
                          if (index == state.blocks.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: PremiumButton(
                                  onPressed: () => ref.read(websiteProvider.notifier).saveWebsite(_businessController.text.isEmpty ? "New Project" : _businessController.text),
                                  width: 200,
                                  child: const Text('PUBLISH SITE'),
                                ),
                              ),
                            );
                          }
                          
                          final block = state.blocks[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildBlockPreview(block, state, isMobile),
                          );
                        },
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockPreview(Map<String, dynamic> block, WebsiteState state, bool isMobile) {
    Widget content;
    switch (block['type']) {
      case 'hero':
        content = Container(
          padding: const EdgeInsets.all(40),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.02) : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                state.heroHeadline, 
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: isMobile ? 24 : 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)
              ),
              const SizedBox(height: 16),
              Text(
                state.heroSubheadline,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: isMobile ? 14 : 16, color: AppColors.textSecondary, fontWeight: FontWeight.w500)
              ),
              const SizedBox(height: 24),
              PremiumButton(onPressed: () {}, child: const Text('Get Started')),
            ],
          ),
        );
        break;
      case 'features':
        content = Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.2) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text('Why Choose Us', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildFeatureItem(LucideIcons.zap, 'Fast'),
                  _buildFeatureItem(LucideIcons.shield, 'Secure'),
                  _buildFeatureItem(LucideIcons.globe, 'Global'),
                ],
              ),
            ],
          ),
        );
        break;
      case 'testimonial':
        content = Container(
          padding: const EdgeInsets.all(32),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            children: [
              Icon(LucideIcons.quote, color: AppColors.primary, size: 32),
              SizedBox(height: 16),
              Text('"This product completely transformed how we do business. Highly recommended!"', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic, fontSize: 16)),
              SizedBox(height: 12),
              Text('- Happy Customer', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
        break;
      case 'cta':
        content = Container(
          padding: const EdgeInsets.all(40),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text('Ready to Start?', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
                child: const Text('Join Now', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
        break;
      default:
        content = const SizedBox.shrink();
    }

    return Stack(
      children: [
        content,
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            icon: const Icon(LucideIcons.x, size: 16, color: Colors.redAccent),
            onPressed: () => ref.read(websiteProvider.notifier).removeBlock(block['id']),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildSitesList(WebsiteState state) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.userWebsites.length,
      itemBuilder: (context, index) {
        final site = state.userWebsites[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(LucideIcons.layout_grid, size: 16, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(site['business_name'] ?? site['name'] ?? 'Untitled Site', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('Status: ${site['status'] ?? 'Published'}', style: const TextStyle(color: AppColors.textDim, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: const Text('LIVE', style: TextStyle(color: AppColors.success, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05);
      },
    );
  }

  Widget _buildFeatureItem(IconData icon, String title) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
