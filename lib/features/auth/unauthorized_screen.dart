import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';

class UnauthorizedScreen extends StatelessWidget {
  const UnauthorizedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient glowing background
          Positioned(
            top: -150,
            left: -150,
            child: Animate(
              onPlay: (c) => c.repeat(reverse: true),
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.redAccent.withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                    stops: const [0.2, 1.0],
                  ),
                ),
              ),
            ).scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 3.seconds)
             .fade(begin: 0.6, end: 1.0, duration: 3.seconds),
          ),
          
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: GlassCard(
                width: 400,
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Animate(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.shield_alert, color: Colors.redAccent, size: 48),
                      ),
                    ).shake(duration: 500.ms, hz: 4),
                    
                    const SizedBox(height: 24),
                    
                    const Text(
                      'ACCESS DENIED',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'You do not have the required permissions to access this area. Please contact your administrator.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    PremiumButton(
                      width: double.infinity,
                      height: 56,
                      backgroundColor: AppColors.primary,
                      onPressed: () => context.go('/'),
                      child: const Text('RETURN TO DASHBOARD'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
