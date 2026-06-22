import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';
import '../../core/motion/motion_constants.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (_emailController.text.isEmpty) return;
    setState(() => _isLoading = true);
    // Real logic would be a call to the backend/supabase here
    await Future.delayed(1500.ms);
    if (mounted) {
      setState(() {
        _isLoading = false;
        _isSent = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Animate(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.key_round, color: AppColors.primary, size: 48),
                    ),
                  ).fadeIn().scale(curve: MotionConstants.elasticCurve),

                  const SizedBox(height: 16),
                  
                  Animate(
                    child: const Text(
                      'Reset Security Key',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.0),
                    ),
                  ).fadeIn(delay: 200.ms).slideY(begin: 0.2),

                  const SizedBox(height: 12),

                  Animate(
                    child: const Text(
                      'Enter your email to receive recovery instructions.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                  ).fadeIn(delay: 300.ms),

                  const SizedBox(height: 32),

                  Animate(
                    child: GlassCard(
                      width: 420,
                      padding: const EdgeInsets.all(32),
                      animate: false,
                      child: _isSent ? _buildSuccessState() : _buildFormState(),
                    ),
                  ).fadeIn(delay: 400.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('GMAIL ADDRESS', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 1.0)),
        const SizedBox(height: 10),
        TextField(
          controller: _emailController,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'name@gmail.com',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
            prefixIcon: const Icon(LucideIcons.mail, size: 18, color: AppColors.primary),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 32),
        PremiumButton(
          isLoading: _isLoading,
          onPressed: _handleReset,
          width: double.infinity,
          child: const Text('SEND RECOVERY LINK'),
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            onPressed: () => context.pop(),
            child: const Text('Back to Sign In', style: TextStyle(color: AppColors.textDim, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Column(
      children: [
        const Icon(LucideIcons.circle_check, color: AppColors.success, size: 48),
        const SizedBox(height: 16),
        const Text('Instructions Sent', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
          'Please check your inbox at ${_emailController.text} to reset your password.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 32),
        PremiumButton(
          onPressed: () => context.pop(),
          width: double.infinity,
          backgroundColor: Colors.white.withValues(alpha: 0.05),
          foregroundColor: Colors.white,
          child: const Text('RETURN TO LOGIN'),
        ),
      ],
    );
  }
}
