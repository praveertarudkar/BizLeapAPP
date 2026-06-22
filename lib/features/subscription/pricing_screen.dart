import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import 'dart:math' as math;

class PricingScreen extends StatelessWidget {
  const PricingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030303), // Very dark background
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: Stack(
        children: [
          // Background Glow Effects
          Positioned(
            top: -200,
            left: -200,
            child: Container(
              width: 800,
              height: 800,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -300,
            right: -200,
            child: Container(
              width: 1000,
              height: 1000,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.1), // Purple glow
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: const Text(
                      'PRICING',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.2),
                  
                  const SizedBox(height: 24),
                  
                  const Text(
                    'Upgrade your AI Copilot',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1.5,
                      height: 1.1,
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                  
                  const SizedBox(height: 16),
                  
                  const Text(
                    'Choose the perfect plan for your business scale.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white60,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                  
                  const SizedBox(height: 64),
                  
                  // Pricing Cards Layout
                  LayoutBuilder(
                    builder: (context, constraints) {
                      bool isDesktop = constraints.maxWidth > 900;
                      if (isDesktop) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(child: _PricingCard(tier: _PricingTier.free)),
                            const SizedBox(width: 24),
                            const Expanded(child: _PricingCard(tier: _PricingTier.starter)),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Transform.scale(
                                scale: 1.05,
                                child: const _PricingCard(tier: _PricingTier.pro),
                              ),
                            ),
                            const SizedBox(width: 24),
                            const Expanded(child: _PricingCard(tier: _PricingTier.enterprise)),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            const _PricingCard(tier: _PricingTier.free),
                            const SizedBox(height: 32),
                            const _PricingCard(tier: _PricingTier.starter),
                            const SizedBox(height: 32),
                            const _PricingCard(tier: _PricingTier.pro),
                            const SizedBox(height: 32),
                            const _PricingCard(tier: _PricingTier.enterprise),
                          ],
                        );
                      }
                    },
                  ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _PricingTier { free, starter, pro, enterprise }

class _PricingCard extends StatefulWidget {
  final _PricingTier tier;
  const _PricingCard({required this.tier});

  @override
  State<_PricingCard> createState() => _PricingCardState();
}

class _PricingCardState extends State<_PricingCard> {
  double _xOffset = 0;
  double _yOffset = 0;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isPro = widget.tier == _PricingTier.pro;
    
    String title = '';
    String price = '';
    String subtitle = '';
    List<String> features = [];
    Color glowColor = Colors.transparent;

    switch (widget.tier) {
      case _PricingTier.free:
        title = 'Free';
        price = '\$0';
        subtitle = 'forever';
        features = [
          'Basic Access',
          'Limited AI Prompts',
          'Community Support',
        ];
        glowColor = Colors.transparent;
        break;
      case _PricingTier.starter:
        title = 'Starter';
        price = '\$29';
        subtitle = 'per month';
        features = [
          'Basic AI Content Generation',
          'Up to 100 CRM Leads',
          'Standard Support',
        ];
        glowColor = Colors.white.withValues(alpha: 0.1);
        break;
      case _PricingTier.pro:
        title = 'Pro';
        price = '\$79';
        subtitle = 'per month';
        features = [
          'Advanced Deal Analysis',
          'Unlimited CRM Leads',
          'Full Social Automation',
          'Priority Support',
        ];
        glowColor = AppColors.primary.withValues(alpha: 0.5);
        break;
      case _PricingTier.enterprise:
        title = 'Enterprise';
        price = 'Custom';
        subtitle = 'contact sales';
        features = [
          'Custom AI Models',
          'Dedicated Account Manager',
          'API Access',
          'White-label options',
        ];
        glowColor = const Color(0xFF8B5CF6).withValues(alpha: 0.3);
        break;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) {
        setState(() {
          _isHovered = false;
          _xOffset = 0;
          _yOffset = 0;
        });
      },
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox;
        final size = box.size;
        final offset = box.globalToLocal(event.position);
        
        // Calculate tilt
        final dx = (offset.dx - size.width / 2) / (size.width / 2);
        final dy = (offset.dy - size.height / 2) / (size.height / 2);

        setState(() {
          _xOffset = dy * 0.1; // Max 10% rotation
          _yOffset = -dx * 0.1;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // perspective
          ..rotateX(_xOffset)
          ..rotateY(_yOffset)
          ..scale(_isHovered ? 1.02 : 1.0),
        transformAlignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPro 
                ? [
                    const Color(0xFF1F1A24),
                    const Color(0xFF101015),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.01),
                  ],
            ),
            border: Border.all(
              color: isPro 
                  ? AppColors.primary.withValues(alpha: _isHovered ? 0.8 : 0.4) 
                  : Colors.white.withValues(alpha: _isHovered ? 0.2 : 0.05),
              width: isPro ? 2 : 1,
            ),
            boxShadow: [
              if (_isHovered)
                BoxShadow(
                  color: glowColor,
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
            ],
          ),
          child: Stack(
            children: [
              if (isPro)
                Positioned(
                  top: 0,
                  right: 24,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'RECOMMENDED',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isPro ? AppColors.primary : Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          price,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          subtitle,
                          style: const TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    ...features.map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 20, color: isPro ? AppColors.primary : Colors.white54),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Action
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPro ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
                          foregroundColor: isPro ? Colors.black : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
