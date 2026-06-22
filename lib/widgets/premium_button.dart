import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';

class PremiumButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? loadingText;
  final bool isLoading;
  final double? width;
  final double height;
  final double borderRadius;
  final List<BoxShadow>? shadow;

  const PremiumButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
    this.loadingText,
    this.width,
    this.height = 56,
    this.borderRadius = 16,
    this.shadow,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
      HapticFeedback.lightImpact();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
    }
  }

  void _handleTapCancel() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null || widget.isLoading;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? MotionConstants.pressedScale : 1.0,
        duration: MotionConstants.fast,
        curve: MotionConstants.premiumCurve,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? AppColors.primary,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.shadow ?? [
              if (!isDisabled)
                BoxShadow(
                  color: (widget.backgroundColor ?? AppColors.primary).withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                  spreadRadius: -5,
                )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Stack(
              children: [
                Center(
                  child: widget.isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.black,
                              ),
                            ),
                            if (widget.loadingText != null) ...[
                              const SizedBox(width: 12),
                              Text(
                                widget.loadingText!,
                                style: TextStyle(
                                  color: widget.foregroundColor ?? Colors.black,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ],
                        )
                      : DefaultTextStyle(
                          style: TextStyle(
                            color: widget.foregroundColor ?? Colors.black,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                          child: widget.child,
                        ),
                ),
                if (!isDisabled)
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: null, // Handled by GestureDetector
                        splashColor: Colors.white.withValues(alpha: 0.1),
                        highlightColor: Colors.transparent,
                      ),
                    ),
                  ),
              ],
            ),
          ).animate(target: widget.isLoading ? 1 : 0)
           .shimmer(duration: 1200.ms, color: Colors.white24)
           .scale(begin: const Offset(1, 1), end: const Offset(0.98, 0.98), duration: 1000.ms, curve: Curves.easeInOut)
           .then(delay: 50.ms)
           .scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1), duration: 1000.ms, curve: Curves.easeInOut),
        ),
      ),
    );
  }
}
