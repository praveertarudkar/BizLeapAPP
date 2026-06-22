import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../core/theme/app_colors.dart';

class SmartNotificationPanel extends StatelessWidget {
  const SmartNotificationPanel({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.3),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: const SmartNotificationPanel(),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic))
              .animate(animation),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width > 500 ? 400 : MediaQuery.of(context).size.width;

    return Material(
      color: Colors.transparent,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            width: width,
            height: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF050505).withValues(alpha: 0.8),
              border: const Border(left: BorderSide(color: Colors.white10)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    children: [
                      _buildSectionTitle('AI INSIGHTS'),
                      const SizedBox(height: 16),
                      _NotificationCard(
                        icon: Icons.auto_graph,
                        iconColor: AppColors.primary,
                        title: 'Viral Potential Detected',
                        description: 'Your recent LinkedIn post about SaaS growth has a 94% chance of going viral. Consider boosting it.',
                        time: '2 mins ago',
                        delay: 100,
                      ),
                      _NotificationCard(
                        icon: Icons.bolt,
                        iconColor: Colors.blueAccent,
                        title: 'Campaign Optimization',
                        description: 'AI has adjusted your Facebook ad spend to target high-converting demographics. Expected +12% ROI.',
                        time: '1 hour ago',
                        delay: 200,
                      ),
                      const SizedBox(height: 32),
                      _buildSectionTitle('ACTIVITY'),
                      const SizedBox(height: 16),
                      _NotificationCard(
                        icon: Icons.group_add,
                        iconColor: Colors.purpleAccent,
                        title: 'New Enterprise Lead',
                        description: 'John Doe from Acme Corp just filled out the pricing form. CRM profile automatically enriched.',
                        time: '3 hours ago',
                        delay: 300,
                      ),
                      _NotificationCard(
                        icon: Icons.check_circle,
                        iconColor: AppColors.success,
                        title: 'Content Published',
                        description: 'Your scheduled 5-part Twitter thread on "Building Startups" has been successfully published.',
                        time: '5 hours ago',
                        delay: 400,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 24, right: 16, top: 32, bottom: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.x, color: Colors.white54),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: Colors.white54,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String time;
  final int delay;

  const _NotificationCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.time,
    required this.delay,
  });

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.white.withValues(alpha: 0.05) : const Color(0xFF0A0A0A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? widget.iconColor.withValues(alpha: 0.5) : const Color(0xFF1A1A1A),
          ),
          boxShadow: [
            if (_isHovered)
              BoxShadow(
                color: widget.iconColor.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: -5,
              )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      Text(
                        widget.time,
                        style: const TextStyle(color: Colors.white30, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.description,
                    style: const TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: widget.delay.ms).slideX(begin: 0.1, curve: Curves.bounceOut),
    );
  }
}
