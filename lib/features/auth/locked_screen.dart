import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_card.dart';

class LockedScreen extends ConsumerWidget {
  const LockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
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
            child: Animate(
              child: GlassCard(
                width: 360,
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.lock, size: 48, color: AppColors.primary)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .shimmer(duration: 2.seconds, color: Colors.white),
                    
                    const SizedBox(height: 24),
                    
                    Text(
                      user?.fullName ?? 'Workspace Locked',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      user?.email ?? 'Please authenticate to continue',
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6)),
                    ),
                    
                    const SizedBox(height: 48),
                    
                    InkWell(
                      onTap: () => ref.read(authProvider.notifier).unlockApp(),
                      borderRadius: BorderRadius.circular(100),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.1),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(LucideIcons.scan_face, size: 32, color: AppColors.primary),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    TextButton(
                      onPressed: () => ref.read(authProvider.notifier).logout(),
                      child: Text('Sign Out', style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
                    ),
                  ],
                ),
              ),
            ).fadeIn().slideY(begin: 0.1),
          ),
        ],
      ),
    );
  }
}
