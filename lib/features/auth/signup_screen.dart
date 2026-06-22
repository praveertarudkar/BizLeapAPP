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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscured = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || _nameController.text.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    final success = await ref.read(authProvider.notifier).register(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(),
    );

    if (success && mounted) {
      context.go('/');
    } else if (mounted) {
      _showError(ref.read(authProvider).error ?? 'Signup failed');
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
    final state = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .blur(begin: const Offset(60, 60), end: const Offset(100, 100), duration: 4.seconds),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Animate(
                    child: const Icon(LucideIcons.user_plus, color: AppColors.primary, size: 64),
                  ).fadeIn().scale(begin: const Offset(0.8, 0.8), curve: MotionConstants.elasticCurve),

                  const SizedBox(height: 16),
                  
                  Animate(
                    child: const Text(
                      'Join the Network',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.0),
                    ),
                  ).fadeIn(delay: 200.ms).slideY(begin: 0.2),

                  const SizedBox(height: 32),

                  Animate(
                    child: GlassCard(
                      width: 420,
                      padding: const EdgeInsets.all(32),
                      animate: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTextField('Full Name', _nameController, LucideIcons.user, 'Elon Musk'),
                          const SizedBox(height: 24),
                          _buildTextField('Email Address', _emailController, LucideIcons.mail, 'name@company.com'),
                          const SizedBox(height: 24),
                          _buildTextField(
                            'Password', 
                            _passwordController, 
                            LucideIcons.shield, 
                            '••••••••',
                            isPassword: true,
                            isObscured: _isObscured,
                            onToggleObscure: () => setState(() => _isObscured = !_isObscured),
                          ),
                          const SizedBox(height: 40),
                          PremiumButton(
                            isLoading: state.isLoading,
                            onPressed: _handleSignup,
                            width: double.infinity,
                            child: const Text('CREATE ACCOUNT'),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: TextButton(
                              onPressed: () => context.pop(),
                              child: const Text(
                                'Already have an account? Sign In',
                                style: TextStyle(color: AppColors.textDim, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, String hint, {bool isPassword = false, bool isObscured = false, VoidCallback? onToggleObscure}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 1.0)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          obscureText: isObscured,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
            prefixIcon: Icon(icon, size: 18, color: AppColors.primary.withValues(alpha: 0.5)),
            suffixIcon: isPassword ? IconButton(icon: Icon(isObscured ? LucideIcons.eye_off : LucideIcons.eye, size: 18), onPressed: onToggleObscure) : null,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
      ],
    );
  }
}
