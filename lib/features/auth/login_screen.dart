import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';
import '../../core/motion/motion_constants.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isGoogleLoading = false;
  bool _isGuestLoading = false;
  bool _isOtpLoading = false;
  bool _isPhoneOtpLoading = false;
  int _secretTapCount = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address');
      return;
    }

    setState(() => _isOtpLoading = true);
    final success = await ref.read(authProvider.notifier).requestOtp(email);
    
    if (mounted) {
      setState(() => _isOtpLoading = false);
      if (success) {
        context.push('/otp', extra: {'type': 'email', 'value': email});
      } else {
        _showError(ref.read(authProvider).error ?? 'Failed to send OTP');
      }
    }
  }

  Future<void> _handleSendPhoneOtp() async {
    String phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      _showError('Please enter a valid phone number');
      return;
    }

    // Auto prepend 91 for Indian numbers if only 10 digits were entered
    if (phone.length == 10 && !phone.startsWith('91')) {
      phone = '91$phone';
    }

    setState(() => _isPhoneOtpLoading = true);
    final success = await ref.read(authProvider.notifier).requestPhoneOtp(phone);
    
    if (mounted) {
      setState(() => _isPhoneOtpLoading = false);
      if (success) {
        context.push('/otp', extra: {'type': 'phone', 'value': phone});
      } else {
        _showError(ref.read(authProvider).error ?? 'Failed to send OTP to phone');
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);
    final success = await ref.read(authProvider.notifier).signInWithGoogle();
    if (!success && mounted) {
      setState(() => _isGoogleLoading = false);
      _showError(ref.read(authProvider).error ?? 'Google Sign-In failed');
    }
  }

  Future<void> _handleGuestSignIn() async {
    setState(() => _isGuestLoading = true);
    final success = await ref.read(authProvider.notifier).guestLogin();
    if (!success && mounted) {
      setState(() => _isGuestLoading = false);
      _showError(ref.read(authProvider).error ?? 'Guest Login failed');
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

  void _handleSecretTap() {
    _secretTapCount++;
    if (_secretTapCount == 5) {
      _secretTapCount = 0;
      HapticFeedback.heavyImpact();
      _showDeveloperLoginDialog();
    }
  }

  void _showDeveloperLoginDialog() {
    final devKeyController = TextEditingController();
    bool isVerifying = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: GlassCard(
              width: 400,
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.terminal, color: AppColors.primary, size: 48),
                  const SizedBox(height: 16),
                  const Text('DEVELOPER OVERRIDE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 24),
                  TextField(
                    controller: devKeyController,
                    obscureText: true,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: 'Enter Secret Key',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  PremiumButton(
                    width: double.infinity,
                    isLoading: isVerifying,
                    onPressed: () async {
                      setStateDialog(() => isVerifying = true);
                      final success = await ref.read(authProvider.notifier).developerLogin(devKeyController.text);
                      if (success) {
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          context.go('/dev-dashboard');
                        }
                      } else {
                        setStateDialog(() => isVerifying = false);
                        if (ctx.mounted) _showError('Invalid Developer Key');
                      }
                    },
                    child: const Text('BYPASS LOGIN'),
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Animation
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .moveY(begin: 0, end: 100, duration: 4.seconds, curve: Curves.easeInOut)
             .blur(begin: const Offset(60, 60), end: const Offset(100, 100)),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Animate(
                    child: const Icon(LucideIcons.trending_up, color: AppColors.primary, size: 72),
                  ).fadeIn(duration: 800.ms).scale(begin: const Offset(0.5, 0.5), curve: MotionConstants.elasticCurve),
                  
                  const SizedBox(height: 32),
                  
                  Animate(
                    child: GestureDetector(
                      onTap: _handleSecretTap,
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                          children: [
                            TextSpan(text: 'BIZ', style: TextStyle(color: Colors.white)),
                            TextSpan(text: 'LEAP', style: TextStyle(color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ),
                  ).fadeIn(delay: 200.ms).slideY(begin: 0.2, curve: MotionConstants.premiumCurve),

                  const SizedBox(height: 8),

                  Animate(
                    child: const Text(
                      'The Next Generation AI Marketing OS',
                      style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 0.5),
                    ),
                  ).fadeIn(delay: 300.ms),

                  const SizedBox(height: 48),

                  // Auth Card
                  Animate(
                    child: GlassCard(
                      width: 420,
                      padding: const EdgeInsets.all(32),
                      animate: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'WELCOME BACK', 
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5)
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sign in securely with your Google account to access your workspace.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textDim, fontSize: 13),
                          ),
                          const SizedBox(height: 32),
                          
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                              decoration: InputDecoration(
                                hintText: 'Enter your email address',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.03),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
                                prefixIcon: const Icon(LucideIcons.mail, color: AppColors.textDim, size: 20),
                              ),
                            ),
                            const SizedBox(height: 16),
                            PremiumButton(
                              height: 60,
                              width: double.infinity,
                              onPressed: (_isGoogleLoading || _isGuestLoading || _isOtpLoading || _isPhoneOtpLoading) ? null : _handleSendOtp,
                              isLoading: _isOtpLoading,
                              child: const Text('SEND EMAIL OTP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                              decoration: InputDecoration(
                                hintText: 'Enter your phone number',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.03),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
                                prefixIcon: const Icon(LucideIcons.phone, color: AppColors.textDim, size: 20),
                              ),
                            ),
                            const SizedBox(height: 16),
                            PremiumButton(
                              height: 60,
                              width: double.infinity,
                              onPressed: (_isGoogleLoading || _isGuestLoading || _isOtpLoading || _isPhoneOtpLoading) ? null : _handleSendPhoneOtp,
                              isLoading: _isPhoneOtpLoading,
                              child: const Text('SEND PHONE OTP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(height: 32),
                            
                            // Divider
                            Row(
                              children: [
                                Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text('OR CONTINUE WITH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textDim, letterSpacing: 1.0)),
                                ),
                                Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
                              ],
                            ),
                            const SizedBox(height: 32),
                            
                            PremiumButton(
                              height: 60,
                              width: double.infinity,
                              onPressed: (_isGoogleLoading || _isGuestLoading || _isOtpLoading || _isPhoneOtpLoading) ? null : _handleGoogleSignIn,
                              isLoading: _isGoogleLoading,
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              foregroundColor: Colors.white,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons.globe, size: 20),
                                  SizedBox(width: 12),
                                  Text('GOOGLE', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            PremiumButton(
                              height: 60,
                              width: double.infinity,
                              onPressed: (_isGoogleLoading || _isGuestLoading || _isOtpLoading || _isPhoneOtpLoading) ? null : _handleGuestSignIn,
                              isLoading: _isGuestLoading,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              foregroundColor: AppColors.primary,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons.user, size: 20),
                                  SizedBox(width: 12),
                                  Text('CONTINUE AS GUEST', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ),
                  ).fadeIn(delay: 500.ms).slideY(begin: 0.1, curve: MotionConstants.premiumCurve),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
