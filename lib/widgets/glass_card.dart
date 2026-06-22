import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';

class GlassCard extends ConsumerStatefulWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double blur;
  final bool animate;
  final VoidCallback? onTap;
  final bool useHoverScale;

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.borderRadius = 24,
    this.blur = 20,
    this.animate = true,
    this.onTap,
    this.useHoverScale = true,
  });

  @override
  ConsumerState<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends ConsumerState<GlassCard> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeState = ref.watch(themeProvider);
    final intensity = themeState.glassIntensity;

    Widget card = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTapDown: (_) {
          if (widget.onTap != null) {
            setState(() => _isPressed = true);
            HapticFeedback.selectionClick();
          }
        },
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: MotionConstants.medium,
          curve: MotionConstants.premiumCurve,
          transform: _getTransform(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: widget.blur * intensity, sigmaY: widget.blur * intensity),
              child: Container(
                width: widget.width,
                height: widget.height,
                padding: widget.padding,
                decoration: BoxDecoration(
                  color: _isHovered 
                    ? (isDark ? Colors.white.withValues(alpha: 0.12 * intensity) : Colors.black.withValues(alpha: 0.05 * intensity))
                    : (isDark ? AppColors.glass.withValues(alpha: AppColors.glass.a * intensity) : Colors.white.withValues(alpha: 0.6 * intensity)),
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: Border.all(
                    color: _isHovered 
                      ? AppColors.primary.withValues(alpha: 0.4 * intensity) 
                      : (isDark ? Colors.white.withValues(alpha: 0.08 * intensity) : Colors.black.withValues(alpha: 0.05 * intensity)),
                    width: 1.2,
                  ),
                  gradient: isDark ? LinearGradient(
                    colors: [
                      _isHovered ? Colors.white.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.1),
                      Colors.white.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ) : null,
                  boxShadow: [
                    if (_isHovered)
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 30,
                        spreadRadius: -10,
                        offset: const Offset(0, 15),
                      )
                  ],
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.animate) {
      return Animate(child: card)
          .fadeIn(duration: MotionConstants.verySlow, curve: Curves.easeOut)
          .scale(begin: const Offset(0.96, 0.96), curve: MotionConstants.premiumCurve)
          .shimmer(delay: 400.ms, duration: 1500.ms, color: Colors.white.withValues(alpha: 0.1));
    }

    return card;
  }

  Matrix4 _getTransform() {
    if (_isPressed) {
      final s = MotionConstants.pressedScale;
      return Matrix4.diagonal3Values(s, s, 1.0);
    }
    if (_isHovered && widget.useHoverScale) {
      final s = MotionConstants.hoverScale;
      return Matrix4.translationValues(0.0, -8.0, 0.0)..multiply(Matrix4.diagonal3Values(s, s, 1.0));
    }
    return Matrix4.identity();
  }
}
