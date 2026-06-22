import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WalkthroughStep {
  final GlobalKey key;
  final String title;
  final String description;

  WalkthroughStep({
    required this.key,
    required this.title,
    required this.description,
  });
}

class WalkthroughService {
  OverlayEntry? _overlayEntry;
  int _currentStep = 0;
  List<WalkthroughStep> _steps = [];
  BuildContext? _context;

  static final WalkthroughService instance = WalkthroughService._internal();
  WalkthroughService._internal();

  Future<bool> hasSeenWalkthrough() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_seen_walkthrough') ?? false;
  }

  Future<void> markWalkthroughSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_walkthrough', true);
  }

  void startWalkthrough(BuildContext context, List<WalkthroughStep> steps) async {
    if (steps.isEmpty) return;
    
    bool seen = await hasSeenWalkthrough();
    if (seen) return; // Only show once

    _context = context;
    _steps = steps;
    _currentStep = 0;
    
    _showOverlay();
  }

  void _showOverlay() {
    if (_context == null || _steps.isEmpty) return;

    _removeOverlay();

    final step = _steps[_currentStep];
    final renderBox = step.key.currentContext?.findRenderObject() as RenderBox?;
    
    if (renderBox == null) {
      // If widget not found on screen, skip to next
      _nextStep();
      return;
    }

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => _buildOverlayContent(size, offset, step),
    );

    Overlay.of(_context!).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      _currentStep++;
      _showOverlay();
    } else {
      _endWalkthrough();
    }
  }

  void _endWalkthrough() {
    _removeOverlay();
    markWalkthroughSeen();
  }

  Widget _buildOverlayContent(Size size, Offset offset, WalkthroughStep step) {
    // Add some padding to the spotlight hole
    final padding = 10.0;
    final rect = Rect.fromLTWH(
      offset.dx - padding, 
      offset.dy - padding, 
      size.width + (padding * 2), 
      size.height + (padding * 2)
    );

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Semi-transparent background with a hole
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.8),
              BlendMode.srcOut,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black,
                backgroundBlendMode: BlendMode.dstOut,
              ),
              child: Stack(
                children: [
                  Positioned.fromRect(
                    rect: rect,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 300.ms),

          // Glowing border around the hole
          Positioned.fromRect(
            rect: rect,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 2),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1.seconds),

          // Content Box
          Positioned(
            top: offset.dy + size.height + 20 > MediaQuery.of(_context!).size.height - 150 
                 ? offset.dy - 120 // Put above if too close to bottom
                 : offset.dy + size.height + 20, // Put below normally
            left: offset.dx < 50 ? 20 : offset.dx > MediaQuery.of(_context!).size.width - 300 ? MediaQuery.of(_context!).size.width - 320 : offset.dx,
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(step.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(step.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _endWalkthrough,
                        child: const Text('Skip', style: TextStyle(color: AppColors.textDim)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: _nextStep,
                        child: Text(_currentStep < _steps.length - 1 ? 'Next' : 'Finish'),
                      ),
                    ],
                  )
                ],
              ),
            ).animate().slideY(begin: 0.1).fadeIn(),
          ),
        ],
      ),
    );
  }
}
