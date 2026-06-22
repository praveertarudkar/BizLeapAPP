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
import 'video_creator_controller.dart';
import '../widgets/premium_button.dart';

class VideoCreatorScreen extends ConsumerStatefulWidget {
  const VideoCreatorScreen({super.key});

  @override
  ConsumerState<VideoCreatorScreen> createState() => _VideoCreatorScreenState();
}

class _VideoCreatorScreenState extends ConsumerState<VideoCreatorScreen> {
  final TextEditingController _scriptController = TextEditingController();
  String _selectedVoice = 'Nova (Studio Female)';

  @override
  void dispose() {
    _scriptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(videoCreatorProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    // Sync generated script to controller text
    if (state.generatedScript != null && state.generatedScript != _scriptController.text) {
      _scriptController.text = state.generatedScript!;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Video Engine', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
                      const Text('AI Video Creator', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                      const SizedBox(height: 8),
                      const Text('Synthesize viral shorts and reels with neural voiceovers.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 40),
                    ],
                    
                    if (isMobile)
                      _buildMobileLayout(state)
                    else
                      _buildDesktopLayout(state),

                    if (state.projects.isNotEmpty) ...[
                      const SizedBox(height: 60),
                      const Text('Project Archive', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      const SizedBox(height: 24),
                      _buildProjectList(state),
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

  Widget _buildDesktopLayout(VideoCreatorState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Animate(child: _buildVideoPreview(450, state.generatedScript))
                  .fadeIn(duration: MotionConstants.medium)
                  .scale(begin: const Offset(0.98, 0.98), curve: MotionConstants.premiumCurve),
              const SizedBox(height: 24),
              Animate(child: _buildTimeline())
                  .fadeIn(delay: 200.ms)
                  .slideY(begin: 0.1, curve: MotionConstants.premiumCurve),
            ],
          ),
        ),
        const SizedBox(width: 32),
        Animate(child: _buildPropertiesPanel(state))
            .fadeIn(delay: 400.ms)
            .slideX(begin: 0.05, curve: MotionConstants.premiumCurve),
      ],
    );
  }

  Widget _buildMobileLayout(VideoCreatorState state) {
    return Column(
      children: [
        Animate(child: _buildVideoPreview(350, state.generatedScript))
            .fadeIn()
            .scale(begin: const Offset(0.98, 0.98)),
        const SizedBox(height: 24),
        Animate(child: _buildTimeline())
            .fadeIn(delay: 200.ms),
        const SizedBox(height: 24),
        Animate(child: _buildPropertiesPanel(state))
            .fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildVideoPreview(double height, String? script) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return GlassCard(
        height: height,
        padding: EdgeInsets.zero,
        child: Center(
          child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Container(
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                image: NetworkImage('https://picsum.photos/400/700?video'),
                fit: BoxFit.cover,
                opacity: 0.5,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(LucideIcons.play, size: 64, color: AppColors.primary.withValues(alpha: 0.8)),
                ),
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (script != null && script.isNotEmpty)
                        Text(
                          script.length > 60 ? '${script.substring(0, 60)}...' : script,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppColors.primary : Colors.white),
                        ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: 0.4, backgroundColor: Colors.white12, color: isDark ? AppColors.primary : Colors.white, minHeight: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      );
    });
  }

  Widget _buildTimeline() {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return GlassCard(
      height: 220,
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(LucideIcons.clock, size: 14, color: AppColors.textDim),
              SizedBox(width: 8),
              Text('00:12 / 00:30', style: TextStyle(fontSize: 12, color: AppColors.textDim, fontWeight: FontWeight.w700)),
              Spacer(),
              Icon(LucideIcons.scissors, size: 18, color: AppColors.textDim),
              SizedBox(width: 18),
              Icon(LucideIcons.mic, size: 18, color: AppColors.textDim),
              SizedBox(width: 18),
              Icon(LucideIcons.type, size: 18, color: AppColors.textDim),
              SizedBox(width: 18),
              Icon(LucideIcons.image, size: 18, color: AppColors.textDim),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
              ),
              child: Stack(
                children: [
                  ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(12),
                    children: List.generate(8, (index) => _TimelineClip(index: index)),
                  ),
                  Positioned(
                    left: 150,
                    top: 0,
                    bottom: 0,
                    width: 2,
                    child: Container(color: Colors.redAccent),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      );
    });
  }

  Widget _buildPropertiesPanel(VideoCreatorState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return GlassCard(
          width: constraints.maxWidth > 340 ? 340 : double.infinity,
          height: 550,
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('NEURAL SCRIPT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
              const SizedBox(height: 20),
              TextField(
                controller: _scriptController,
                maxLines: 8,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14, fontWeight: FontWeight.w600, height: 1.5),
                decoration: InputDecoration(
                  hintText: 'Describe your video concept...',
                  hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.3)),
                  filled: true,
                  fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.02),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(18),
                ),
              ),
              const SizedBox(height: 16),
              PremiumButton(
                height: 48,
                onPressed: state.isLoading ? null : () => ref.read(videoCreatorProvider.notifier).generateScript(_scriptController.text),
                isLoading: state.isLoading,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                foregroundColor: Colors.white,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.sparkles, size: 14),
                    SizedBox(width: 8),
                    Text('AI REFINE SCRIPT', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('VOICE SYNTHESIS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              _VoiceOption(name: 'Nova (Studio Female)', isActive: _selectedVoice == 'Nova (Studio Female)', onTap: () => setState(() => _selectedVoice = 'Nova (Studio Female)')),
              _VoiceOption(name: 'Echo (Dynamic Male)', isActive: _selectedVoice == 'Echo (Dynamic Male)', onTap: () => setState(() => _selectedVoice = 'Echo (Dynamic Male)')),
              const SizedBox(height: 40),
              PremiumButton(
                onPressed: () => ref.read(videoCreatorProvider.notifier).saveProject("New Video", _scriptController.text, _selectedVoice),
                width: double.infinity,
                child: const Text('SAVE PROJECT'),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildProjectList(VideoCreatorState state) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.projects.length,
      itemBuilder: (context, index) {
        final project = state.projects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.all(20),
            animate: false,
            useHoverScale: true,
            onTap: () => setState(() => _scriptController.text = project['script'] ?? ''),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(LucideIcons.video, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project['title'] ?? 'Untitled', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(project['voiceover_name'] ?? 'Nova', style: TextStyle(color: isDark ? AppColors.textDim : Colors.black54, fontSize: 12, fontWeight: FontWeight.w600)),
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

class _TimelineClip extends StatelessWidget {
  final int index;
  const _TimelineClip({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.image, size: 20, color: AppColors.primary),
            const SizedBox(height: 8),
            Text('Clip ${index + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

class _VoiceOption extends StatelessWidget {
  final String name;
  final bool isActive;
  final VoidCallback onTap;
  const _VoiceOption({required this.name, required this.isActive, required this.onTap});

  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.1) : (isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive ? AppColors.primary.withValues(alpha: 0.4) : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))),
        ),
        child: Row(
          children: [
            Icon(isActive ? LucideIcons.circle_dot : LucideIcons.circle, size: 16, color: isActive ? AppColors.primary : AppColors.textDim),
            const SizedBox(width: 12),
            Text(name, style: TextStyle(fontSize: 13, color: isActive ? (isDark ? Colors.white : Colors.black) : (isDark ? AppColors.textSecondary : Colors.black54), fontWeight: isActive ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
