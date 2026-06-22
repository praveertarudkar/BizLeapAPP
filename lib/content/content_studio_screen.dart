import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/responsive_layout.dart';
import '../core/theme/app_colors.dart';
import '../widgets/custom_toast.dart';
import 'content_studio_controller.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/brand_top_bar.dart';
import '../widgets/main_bottom_nav_bar.dart';

class ContentStudioScreen extends ConsumerStatefulWidget {
  const ContentStudioScreen({super.key});

  @override
  ConsumerState<ContentStudioScreen> createState() => _ContentStudioScreenState();
}

class _ContentStudioScreenState extends ConsumerState<ContentStudioScreen> {
  final TextEditingController _promptController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  bool _isGenerating = false;

  @override
  void dispose() {
    _promptController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _startGeneration() async {
    if (_promptController.text.trim().isEmpty) return;
    
    setState(() => _isGenerating = true);
    
    // Simulate generation delay
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    await ref.read(contentStudioProvider.notifier).generateContent(_promptController.text);
    
    if (mounted) {
      CustomToast.show(context, 'Content Generated Successfully!');
      setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final state = ref.watch(contentStudioProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface, // Clean solid background
        appBar: const BrandTopBar(title: 'AI Workspace'),
        drawer: const Drawer(child: MainSidebar()),
        bottomNavigationBar: isMobile ? const MainBottomNavBar() : null,
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 24.0 : 40.0, vertical: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  
                  const SizedBox(height: 32),
                  
                  // Headline
                  _buildHeadline(isDark).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                  
                  const SizedBox(height: 64),
                  
                  // Super Input Box
                  if (state.generatedContent.isEmpty && !_isGenerating)
                    _buildSuperInput(isDark, isMobile).animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.95, 0.95))
                  else if (_isGenerating)
                    _buildGeneratingState(isDark)
                  else
                    _buildResultView(state, isDark).animate().fadeIn().slideY(begin: 0.1),
                  
                  const SizedBox(height: 48),
                  
                  // Secondary Action Pills
                  if (state.generatedContent.isEmpty && !_isGenerating)
                    _buildSecondaryActions(isDark, isMobile).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }



  Widget _buildHeadline(bool isDark) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Your Ultimate ',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w300, // Elegant thin weight
            color: isDark ? Colors.white : Colors.black87,
            letterSpacing: -1.0,
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white24 : Colors.black12, width: 2),
          ),
          child: Icon(LucideIcons.bot, size: 36, color: isDark ? Colors.white : Colors.black87),
        ),
        Text(
          'AI Agent Workspace',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800, // Bold weight
            color: isDark ? Colors.white : Colors.black,
            letterSpacing: -1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSuperInput(bool isDark, bool isMobile) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 900),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111111) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.03),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _promptController,
            focusNode: _focusNode,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(
              fontSize: 20,
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Ask a question, or assign a task...',
              hintStyle: TextStyle(
                color: isDark ? Colors.white30 : Colors.black38,
                fontSize: 20,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            onSubmitted: (_) => _startGeneration(),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildInnerActionChip(LucideIcons.plus, '', isDark, isIconOnly: true),
              const SizedBox(width: 8),
              if (!isMobile) ...[
                _buildInnerActionChip(LucideIcons.monitor_play, 'AI Slides', isDark),
                const SizedBox(width: 8),
                _buildInnerActionChip(LucideIcons.image, 'AI Image', isDark),
                const SizedBox(width: 8),
                _buildInnerActionChip(LucideIcons.file_text, 'AI Document', isDark),
                const SizedBox(width: 8),
                _buildInnerActionChip(LucideIcons.lightbulb, 'Deep Research', isDark),
              ],
              const Spacer(),
              Text('Instant', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontWeight: FontWeight.w600)),
              Icon(LucideIcons.chevron_down, size: 16, color: isDark ? Colors.white54 : Colors.black54),
              const SizedBox(width: 16),
              Icon(LucideIcons.mic, size: 20, color: isDark ? Colors.white54 : Colors.black54),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _startGeneration,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.arrow_up, size: 20, color: isDark ? Colors.white : Colors.black87),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInnerActionChip(IconData icon, String label, bool isDark, {bool isIconOnly = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isIconOnly ? 10 : 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isDark ? Colors.white54 : Colors.black54),
          if (!isIconOnly) ...[
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : Colors.black54)),
          ],
        ],
      ),
    );
  }

  Widget _buildSecondaryActions(bool isDark, bool isMobile) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        _buildOuterActionChip(LucideIcons.message_square, 'Social Media Post', isDark),
        _buildOuterActionChip(LucideIcons.palette, 'Visual Design', isDark),
        _buildOuterActionChip(LucideIcons.building, 'Industry Research', isDark),
        _buildOuterActionChip(LucideIcons.message_circle, 'AI Chat', isDark, showUnlimited: true),
        _buildOuterActionChip(LucideIcons.video, 'AI Video', isDark),
        _buildOuterActionChip(LucideIcons.image, 'Image Models', isDark),
      ],
    );
  }

  Widget _buildOuterActionChip(IconData icon, String label, bool isDark, {bool showUnlimited = false}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.white,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: isDark ? Colors.white54 : Colors.black54),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.black54)),
              ],
            ),
          ),
          if (showUnlimited)
            Positioned(
              top: -8,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Unlimited', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGeneratingState(bool isDark) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 900),
      height: 200,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111111) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(width: 24),
            Text(
              'Synthesizing Output...',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView(ContentStudioState state, bool isDark) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 900),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111111) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.03),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success, size: 24),
                const SizedBox(width: 12),
                Text('Task Complete', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    _promptController.clear();
                    ref.invalidate(contentStudioProvider);
                  },
                  icon: const Icon(LucideIcons.rotate_ccw, size: 16),
                  label: const Text('New Task'),
                  style: TextButton.styleFrom(foregroundColor: isDark ? Colors.white54 : Colors.black54),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
          Padding(
            padding: const EdgeInsets.all(32),
            child: SelectableText(
              state.generatedContent,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
