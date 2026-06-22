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
import '../widgets/premium_button.dart';
import 'graphic_designer_controller.dart';

class GraphicDesignerScreen extends ConsumerStatefulWidget {
  const GraphicDesignerScreen({super.key});

  @override
  ConsumerState<GraphicDesignerScreen> createState() => _GraphicDesignerScreenState();
}

class _GraphicDesignerScreenState extends ConsumerState<GraphicDesignerScreen> {
  final TextEditingController _promptController = TextEditingController();
  String _selectedStyle = 'Photorealistic';
  String _selectedRatio = '1:1';

  final List<String> _ratios = ['1:1', '16:9', '9:16'];

  final List<String> _styles = [
    'Photorealistic',
    'Digital Art',
    'Minimalist',
    'Neon Cyberpunk',
    'Oil Painting',
    '3D Render'
  ];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(graphicDesignerProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Creative Engine', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
                      const Text('AI Graphic Designer', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                      const SizedBox(height: 8),
                      const Text('Synthesize professional marketing assets with Gemini.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 40),
                    ],
                    
                    if (isMobile)
                      _buildMobileLayout(state)
                    else
                      _buildDesktopLayout(state),

                    if (state.gallery.isNotEmpty) ...[
                      const SizedBox(height: 60),
                      const Text('Asset Vault', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      const SizedBox(height: 24),
                      _buildGallery(state),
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

  Widget _buildDesktopLayout(GraphicDesignerState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Animate(child: _buildCanvas(550, state.latestImageUrl))
              .fadeIn(duration: MotionConstants.medium)
              .scale(begin: const Offset(0.98, 0.98), curve: MotionConstants.premiumCurve),
        ),
        const SizedBox(width: 32),
        Animate(child: _buildPropertiesPanel(state))
            .fadeIn(delay: 200.ms)
            .slideX(begin: 0.05, curve: MotionConstants.premiumCurve),
      ],
    );
  }

  Widget _buildMobileLayout(GraphicDesignerState state) {
    return Column(
      children: [
        Animate(child: _buildCanvas(350, state.latestImageUrl))
            .fadeIn()
            .scale(begin: const Offset(0.98, 0.98)),
        const SizedBox(height: 24),
        Animate(child: _buildPropertiesPanel(state))
            .fadeIn(delay: 200.ms),
      ],
    );
  }

  Widget _buildCanvas(double height, String? imageUrl) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return GlassCard(
        height: height,
        child: Center(
          child: imageUrl == null 
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.sparkles, size: 64, color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                  const SizedBox(height: 20),
                  Text('Neural Synthesis Ready', style: TextStyle(color: isDark ? AppColors.textDim : Colors.black54, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
                ],
              )
          : Container(
              margin: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 40, offset: const Offset(0, 20))],
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: PremiumButton(
                      height: 44,
                      width: 140,
                      onPressed: () {}, 
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.download, size: 16),
                          SizedBox(width: 8),
                          Text('EXPORT', style: TextStyle(fontSize: 12)),
                        ],
                      )
                    ),
                  ),
                ],
              ),
            ),
        ),
      );
    });
  }

  Widget _buildPropertiesPanel(GraphicDesignerState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return GlassCard(
          width: constraints.maxWidth > 340 ? 340 : double.infinity,
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('DESIGN PROMPT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: TextField(
                  controller: _promptController,
                  maxLines: 4,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14, fontWeight: FontWeight.w600, height: 1.5),
                  decoration: InputDecoration(
                    hintText: 'Describe your visual concept...',
                    hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.3)),
                    filled: true,
                    fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.02),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                    contentPadding: const EdgeInsets.all(18),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('ASPECT RATIO', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              Row(
                children: _ratios.map((ratio) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _StyleChip(
                      label: ratio,
                      isActive: _selectedRatio == ratio,
                      onTap: () => setState(() => _selectedRatio = ratio),
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 24),
              const Text('ARTISTIC STYLE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((style) => _StyleChip(
                  label: style, 
                  isActive: _selectedStyle == style,
                  onTap: () => setState(() => _selectedStyle = style),
                )).toList(),
              ),
              const SizedBox(height: 40),
              PremiumButton(
                isLoading: state.isLoading,
                loadingText: 'Generating...',
                onPressed: () => ref.read(graphicDesignerProvider.notifier).generateAndSave(_promptController.text, _selectedStyle),
                width: double.infinity,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.wand, size: 18),
                    SizedBox(width: 12),
                    Text('SYNTHESIZE'),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildGallery(GraphicDesignerState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 800 ? 3 : 2);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.0,
          ),
          itemCount: state.gallery.length,
          itemBuilder: (context, index) {
            final asset = state.gallery[index];
            return _GalleryItem(asset: asset, index: index);
          },
        );
      }
    );
  }
}

class _GalleryItem extends StatelessWidget {
  final Map<String, dynamic> asset;
  final int index;
  const _GalleryItem({required this.asset, required this.index});

  @override
  Widget build(BuildContext context) {
    return Animate(
      child: GlassCard(
        padding: EdgeInsets.zero,
        animate: false,
        useHoverScale: true,
        onTap: () {},
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(asset['image_url'] ?? '', fit: BoxFit.cover),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset['prompt'] ?? 'No Prompt', 
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    asset['style'] ?? 'Unknown',
                    style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).fadeIn(delay: (index * 50).ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class _StyleChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _StyleChip({required this.label, required this.isActive, required this.onTap});

  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: MotionConstants.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? AppColors.primary : Colors.transparent),
        ),
        child: Center(
          child: Text(
            label, 
            style: TextStyle(
              fontSize: 11, 
              fontWeight: FontWeight.w800, 
              color: isActive ? Colors.black : (isDark ? AppColors.textSecondary : Colors.black54),
              letterSpacing: 0.2
            )
          ),
        ),
      ),
    );
  }
}
