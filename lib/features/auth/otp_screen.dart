import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';
import '../../core/motion/motion_constants.dart';
import '../../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String type;
  final String value;
  const OtpScreen({super.key, required this.type, required this.value});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final expectedLength = widget.type == 'phone' ? 4 : 6;
    if (_otpController.text.length < expectedLength) {
      _showError('Please enter the $expectedLength-digit code');
      return;
    }

    final success = widget.type == 'phone'
        ? await ref.read(authProvider.notifier).verifyPhoneOtp(
            widget.value,
            _otpController.text.trim(),
          )
        : await ref.read(authProvider.notifier).verifyOtp(
            widget.value,
            _otpController.text.trim(),
          );

    if (success && mounted) {
      context.go('/');
    } else if (mounted) {
      _showError(ref.read(authProvider).error ?? 'Verification failed');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevron_left, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(LucideIcons.shield_check, color: AppColors.primary, size: 64)
                  .animate()
                  .fadeIn(duration: const Duration(milliseconds: 600))
                  .scale(curve: MotionConstants.elasticCurve),
              
              const SizedBox(height: 24),
              
              const Text(
                'VERIFICATION',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2.0),
              ).animate().fadeIn(delay: const Duration(milliseconds: 200)),

              const SizedBox(height: 8),

              Animate(
                child: Text(
                  'We sent a code to ${widget.value}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
              ).fadeIn(delay: const Duration(milliseconds: 300)),

              const SizedBox(height: 48),

              Animate(
                child: GlassCard(
                  width: 400,
                  padding: const EdgeInsets.all(32),
                  animate: false,
                  child: Column(
                    children: [
                      Text(widget.type == 'phone' ? 'ENTER 4-DIGIT CODE' : 'ENTER 6-DIGIT CODE', 
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 1.0)
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: widget.type == 'phone' ? 4 : 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: widget.type == 'phone' ? '••••' : '••••••',
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.03),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
                        ),
                      ),
                      const SizedBox(height: 32),
                      PremiumButton(
                        isLoading: authState.isLoading,
                        onPressed: _handleVerify,
                        width: double.infinity,
                        child: const Text('VERIFY & CONTINUE'),
                      ),
                    ],
                  ),
                ),
              ).fadeIn(delay: const Duration(milliseconds: 400)).slideY(begin: 0.1),
            ],
          ),
        ),
      ),
    );
  }
}
