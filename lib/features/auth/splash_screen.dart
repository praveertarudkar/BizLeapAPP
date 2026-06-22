import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/motion/motion_constants.dart';
import '../../providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    print('[Splash] Initializing navigation...');
    // Wait for animation to breathe
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (!mounted) return;

    print('[Splash] Checking auth state...');
    
    // We need to wait for authProvider to finish loading the profile.
    // If it's still loading, we can listen for it to finish.
    final authState = ref.read(authProvider);
    
    if (authState.isLoading) {
      // Wait for it to stop loading
      ref.listenManual(authProvider, (previous, next) {
        if (!next.isLoading && mounted) {
          _redirect(next);
        }
      });
    } else {
      _redirect(authState);
    }
  }

  void _redirect(AuthState state) {
    if (state.user != null) {
      if (state.user!.profileCompleted) {
        print('[Splash] Profile completed, going to Dashboard');
        context.go('/');
      } else {
        print('[Splash] Profile incomplete, going to Onboarding');
        context.go('/onboarding');
      }
    } else {
      print('[Splash] No session found, going to Login');
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient Gradient Mesh Background
          Positioned.fill(
            child: Stack(
              children: [
                Positioned(
                  top: -100,
                  left: -100,
                  child: Animate(
                    onPlay: (c) => c.repeat(reverse: true),
                    child: Container(
                      width: 400,
                      height: 400,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [AppColors.primary.withValues(alpha: 0.15), Colors.transparent],
                        ),
                      ),
                    ),
                  ).move(begin: const Offset(0, 0), end: const Offset(50, 50), duration: 4.seconds)
                   .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 3.seconds),
                ),
                Positioned(
                  bottom: -150,
                  right: -100,
                  child: Animate(
                    onPlay: (c) => c.repeat(reverse: true),
                    child: Container(
                      width: 500,
                      height: 500,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Colors.purpleAccent.withValues(alpha: 0.1), Colors.transparent],
                        ),
                      ),
                    ),
                  ).move(begin: const Offset(0, 0), end: const Offset(-50, -50), duration: 5.seconds)
                   .scale(begin: const Offset(1.2, 1.2), end: const Offset(1, 1), duration: 4.seconds),
                ),
              ],
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Animate(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                    ),
                    child: const Icon(LucideIcons.trending_up, color: AppColors.primary, size: 64),
                  ),
                ).scale(begin: const Offset(0.8, 0.8), curve: MotionConstants.elasticCurve, duration: 600.ms)
                 .shimmer(delay: 800.ms, duration: 1800.ms, color: Colors.white24),

                const SizedBox(height: 32),

                Animate(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 3.0),
                      children: [
                        TextSpan(text: 'BIZ', style: TextStyle(color: Colors.white)),
                        TextSpan(text: 'LEAP', style: TextStyle(color: AppColors.primary)),
                      ],
                    ),
                  ),
                ).slideY(begin: 0.1, curve: MotionConstants.premiumCurve, duration: 600.ms),

                const SizedBox(height: 12),

                Animate(
                  child: const Text(
                    'AI DIGITAL MARKETING OS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4.0,
                    ),
                  ),
                ).fadeIn(delay: 300.ms).slideY(begin: 0.2),
              ],
            ),
          ),

          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Animate(
                child: const SizedBox(
                  width: 140,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.white10,
                    color: AppColors.primary,
                    minHeight: 2,
                  ),
                ),
              ).fadeIn(delay: 1200.ms),
            ),
          ),
        ],
      ),
    );
  }
}
