import 'dart:math' as math;
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/glass_card.dart';
import 'package:flutter/services.dart';
import '../widgets/responsive_layout.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';
import '../widgets/custom_toast.dart';
import 'social_controller.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/brand_top_bar.dart';

class SocialAutomationScreen extends ConsumerStatefulWidget {
  const SocialAutomationScreen({super.key});

  @override
  ConsumerState<SocialAutomationScreen> createState() => _SocialAutomationScreenState();
}

class _SocialAutomationScreenState extends ConsumerState<SocialAutomationScreen> with TickerProviderStateMixin {
  late final AnimationController _neuralNetworkController;
  final TextEditingController _promptController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  int _placeholderIndex = 0;
  Timer? _placeholderTimer;
  final List<String> _placeholders = [
    "What would you like to automate today?",
    "Generate a 30-day LinkedIn growth plan",
    "Create Instagram content for my SaaS",
    "Schedule a product launch campaign",
    "Build a complete social funnel"
  ];

  double _typingIntensity = 0.0;
  Timer? _typingDecayTimer;

  @override
  void initState() {
    super.initState();
    _neuralNetworkController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();

    _placeholderTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_focusNode.hasFocus && _promptController.text.isEmpty) {
        setState(() {
          _placeholderIndex = (_placeholderIndex + 1) % _placeholders.length;
        });
      }
    });

    _promptController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _typingIntensity = math.min(1.0, _typingIntensity + 0.3);
    });
    
    _typingDecayTimer?.cancel();
    _typingDecayTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _typingIntensity = 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _neuralNetworkController.dispose();
    _placeholderTimer?.cancel();
    _typingDecayTimer?.cancel();
    _promptController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: const BrandTopBar(title: 'Social Automation'),
      drawer: const Drawer(child: MainSidebar()),
      body: Stack(
        children: [
          // Dark ambient glows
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
                    const Color(0xFFD9E021).withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 24.0 : 80.0, vertical: 60.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroSection(),
                      const SizedBox(height: 60),
                      _buildCommandCenter(),
                      const SizedBox(height: 60),
                      _buildQuickActions(),
                      const SizedBox(height: 80),
                      _buildPlatformOverview(),
                      const SizedBox(height: 80),
                      _buildVisualPipeline(),
                      const SizedBox(height: 80),
                      _buildContentCalendar(ref.watch(socialProvider)),
                      const SizedBox(height: 80),
                      _buildAutomationBuilder(),
                      const SizedBox(height: 80),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildAnalytics()),
                          const SizedBox(width: 40),
                          Expanded(child: _buildTrends()),
                        ],
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return LayoutBuilder(builder: (context, constraints) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Social Automation',
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2.0, color: Colors.white),
            textAlign: TextAlign.center,
          ).animate().fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 16),
          const Text(
            'Manage, generate, schedule and optimize your entire social media presence using AI.',
            style: TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w400),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
          
          const SizedBox(height: 48),
          
          // Neural Network Centerpiece
          SizedBox(
            height: 400,
            width: double.infinity,
            child: CustomPaint(
              painter: _NeuralNetworkPainter(
                animation: _neuralNetworkController,
                typingIntensity: _typingIntensity,
              ),
            ),
          ).animate().scale(begin: const Offset(0.9, 0.9), duration: 1.seconds, curve: Curves.easeOutCubic),
        ],
      );
    });
  }

  Widget _buildCommandCenter() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: const Color(0xFFD9E021).withValues(alpha: _focusNode.hasFocus ? 0.4 : 0.1),
            width: _focusNode.hasFocus ? 2.0 : 1.0,
          ),
          boxShadow: [
            if (_focusNode.hasFocus)
              BoxShadow(
                color: const Color(0xFFD9E021).withValues(alpha: 0.15),
                blurRadius: 60,
                spreadRadius: 10,
              )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            if (_promptController.text.isEmpty && !_focusNode.hasFocus)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _placeholders[_placeholderIndex],
                  key: ValueKey<int>(_placeholderIndex),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 24, fontWeight: FontWeight.w500),
                ),
              ),
            TextField(
              controller: _promptController,
              focusNode: _focusNode,
              maxLines: 4,
              minLines: 1,
              style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w500, height: 1.4),
              cursorColor: const Color(0xFFD9E021),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
              onSubmitted: (val) {
                if (val.isNotEmpty) {
                  ref.read(socialProvider.notifier).schedulePost(val, ['LinkedIn', 'Twitter']);
                  _promptController.clear();
                }
              },
            ),
          ],
        ),
      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'title': 'Generate Posts', 'icon': Icons.bolt},
      {'title': 'Schedule Campaign', 'icon': Icons.calendar_month},
      {'title': 'Content Calendar', 'icon': Icons.view_timeline},
      {'title': 'Analyze Competitors', 'icon': Icons.radar},
      {'title': 'Track Growth', 'icon': Icons.auto_graph},
      {'title': 'Auto Reply', 'icon': Icons.quickreply},
      {'title': 'Lead Collection', 'icon': Icons.group_add},
      {'title': 'Hashtag Research', 'icon': Icons.tag},
    ];

    return Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: actions.map((a) => _HoverTiltCard(
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          child: Row(
            children: [
              Icon(a['icon'] as IconData, color: const Color(0xFFD9E021), size: 24),
              const SizedBox(width: 16),
              Expanded(child: Text(a['title'] as String, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      )).toList(),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildPlatformOverview() {
    final platforms = [
      {'name': 'Instagram', 'icon': Icons.camera_alt, 'followers': '124K', 'growth': '+12%'},
      {'name': 'LinkedIn', 'icon': Icons.work, 'followers': '45K', 'growth': '+24%'},
      {'name': 'X (Twitter)', 'icon': Icons.flutter_dash, 'followers': '89K', 'growth': '+8%'},
      {'name': 'YouTube', 'icon': Icons.play_arrow, 'followers': '210K', 'growth': '+35%'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Platform Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 32),
        LayoutBuilder(builder: (context, constraints) {
          int cols = constraints.maxWidth > 1000 ? 4 : (constraints.maxWidth > 600 ? 2 : 1);
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: 1.5,
            ),
            itemCount: platforms.length,
            itemBuilder: (context, index) {
              final p = platforms[index];
              return _HoverTiltCard(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF1A1A1A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(p['icon'] as IconData, color: Colors.white, size: 28),
                          Text(p['growth'] as String, style: const TextStyle(color: Color(0xFFD9E021), fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'] as String, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(p['followers'] as String, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildVisualPipeline() {
    final stages = ['Idea', 'Content Creation', 'Optimization', 'Scheduling', 'Publishing', 'Analytics'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('AI Content Pipeline', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 32),
        Container(
          height: 120,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          child: Row(
            children: List.generate(stages.length * 2 - 1, (index) {
              if (index % 2 == 0) {
                // Node
                final stageIndex = index ~/ 2;
                return Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9E021).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Color(0xFFD9E021), size: 16),
                      ),
                      const SizedBox(height: 12),
                      Text(stages[stageIndex], style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    ],
                  ),
                );
              } else {
                // Connection
                return const Expanded(
                  flex: 1,
                  child: Divider(color: Color(0xFFD9E021), thickness: 2),
                );
              }
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildContentCalendar(SocialState state) {
    List<dynamic> calendarData = [];
    bool isJson = false;
    
    if (state.generatedCaption.isNotEmpty && state.generatedCaption.startsWith('[')) {
      try {
        // jsonDecode requires dart:convert which should be at the top
        calendarData = jsonDecode(state.generatedCaption);
        isJson = true;
      } catch (e) {
        // Not valid JSON
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('AI Content Calendar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
            ElevatedButton.icon(
              onPressed: () async {
                HapticFeedback.lightImpact();
                await ref.read(socialProvider.notifier).generateCalendar("Tech Startup");
                
                if (context.mounted) {
                  CustomToast.show(context, '7-Day Plan Generated!');
                }
              },
              icon: const Icon(LucideIcons.calendar, size: 16),
              label: const Text('Generate 7-Day Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD9E021),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          padding: const EdgeInsets.all(32),
          child: state.isLoading 
          ? const Center(child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(color: Color(0xFFD9E021)),
            ))
          : state.generatedCaption.isNotEmpty
          ? (isJson ? Column(
              children: calendarData.map((dayPlan) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 100,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9E021).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Icon(LucideIcons.calendar_days, color: Color(0xFFD9E021), size: 20),
                            const SizedBox(height: 8),
                            Text(dayPlan['day'] ?? '', style: const TextStyle(color: Color(0xFFD9E021), fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(dayPlan['topic'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                                  child: Text(dayPlan['type'] ?? '', style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(dayPlan['post'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ) : Text(
              state.generatedCaption,
              style: const TextStyle(color: Colors.white, height: 1.5, fontSize: 14),
            ))
          : const Center(child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('Calendar is empty. Click Generate to build a 7-day plan.', style: TextStyle(color: Colors.white54)),
            )),
        ),
      ],
    );
  }

  Widget _buildAutomationBuilder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Automation Rules', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: _buildRuleNode('When someone comments', 'Send DM with Link', Icons.comment, Icons.send),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildRuleNode('When lead fills form', 'Add to CRM & Notify', Icons.description, Icons.group),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildRuleNode(String trigger, String action, IconData tIcon, IconData aIcon) {
    return _HoverTiltCard(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF1A1A1A)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(tIcon, color: Colors.white54, size: 20),
                const SizedBox(width: 16),
                Text(trigger, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Align(alignment: Alignment.centerLeft, child: Icon(Icons.arrow_downward, color: Color(0xFFD9E021), size: 20)),
            ),
            Row(
              children: [
                Icon(aIcon, color: const Color(0xFFD9E021), size: 20),
                const SizedBox(width: 16),
                Text(action, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('AI Analytics', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 32),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 24,
          crossAxisSpacing: 24,
          childAspectRatio: 1.5,
          children: [
            _StatCard(title: 'Content Generated', value: 842),
            _StatCard(title: 'Posts Scheduled', value: 45),
            _StatCard(title: 'Engagement Rate', value: 12, suffix: '%', isAccent: true),
            _StatCard(title: 'Follower Growth', value: 2400, suffix: '+'),
          ],
        ),
      ],
    );
  }

  Widget _buildTrends() {
    final trends = ['#AIinMarketing', '#SaaSGrowth', '#FutureOfWork', '#StartupTips'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Trend Discovery', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: Colors.white)),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: trends.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                children: [
                  const Icon(Icons.trending_up, color: Color(0xFFD9E021), size: 20),
                  const SizedBox(width: 16),
                  Text(t, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// CUSTOM PAINTERS & WIDGETS
// ==========================================

class _NeuralNetworkPainter extends CustomPainter {
  final Animation<double> animation;
  final double typingIntensity;

  _NeuralNetworkPainter({required this.animation, required this.typingIntensity}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final t = animation.value * 2 * math.pi;
    final intensity = 1.0 + (typingIntensity * 2.5); // Boost when typing

    // Central Core Aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFD9E021).withValues(alpha: 0.15 * intensity),
          const Color(0xFF2B00FF).withValues(alpha: 0.05 * intensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 250));
    canvas.drawCircle(center, 250, auraPaint);

    // Core Glow
    final coreGlow = Paint()
      ..color = const Color(0xFFD9E021).withValues(alpha: 0.4 * intensity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 50 * intensity);
    canvas.drawCircle(center, 40, coreGlow);

    // Inner Core Solid
    final coreSolid = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 5);
    canvas.drawCircle(center, 15, coreSolid);

    // Define Node Positions with complex organic movement
    final nodes = [
      Offset(center.dx - 180 + math.sin(t * 1.1) * 20, center.dy - 120 + math.cos(t * 0.9) * 15), // Top Left
      Offset(center.dx + 190 + math.cos(t * 1.3) * 25, center.dy - 100 + math.sin(t * 0.8) * 20), // Top Right
      Offset(center.dx - 220 + math.sin(t * 0.7) * 30, center.dy + 80 + math.cos(t * 1.2) * 25),  // Mid Left
      Offset(center.dx + 240 + math.cos(t * 0.9) * 20, center.dy + 70 + math.sin(t * 1.4) * 15),  // Mid Right
      Offset(center.dx - 120 + math.sin(t * 1.5) * 15, center.dy + 160 + math.cos(t * 1.1) * 20), // Bottom Left
      Offset(center.dx + 140 + math.cos(t * 0.8) * 25, center.dy + 150 + math.sin(t * 1.3) * 30), // Bottom Right
    ];

    final labels = ['IG', 'IN', 'X', 'TK', 'YT', 'FB'];

    // Draw Curved Connections
    for (var node in nodes) {
      final path = Path();
      path.moveTo(center.dx, center.dy);
      // Create a smooth bezier curve instead of a straight line
      final controlPoint = Offset(
        center.dx + (node.dx - center.dx) * 0.5 + math.sin(t) * 50,
        center.dy + (node.dy - center.dy) * 0.5 + math.cos(t) * 50,
      );
      path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, node.dx, node.dy);

      final linePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFD9E021).withValues(alpha: 0.6 * intensity),
            const Color(0xFFD9E021).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromPoints(center, node));

      canvas.drawPath(path, linePaint);
      
      // Draw Particles on the curve
      final pathMetrics = path.computeMetrics().first;
      final progress = (animation.value * 2 + (nodes.indexOf(node) * 0.2)) % 1.0;
      final tangent = pathMetrics.getTangentForOffset(pathMetrics.length * progress);
      
      if (tangent != null) {
        final particlePaint = Paint()
          ..color = Colors.white
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(tangent.position, 4.0 * intensity, particlePaint);
        
        final particleGlow = Paint()
          ..color = const Color(0xFFD9E021)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawCircle(tangent.position, 8.0 * intensity, particleGlow);
      }
    }

    // Inter-node connections (faint web)
    final webPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.white.withValues(alpha: 0.05 * intensity);
      
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        if ((nodes[i] - nodes[j]).distance < 300) {
          canvas.drawLine(nodes[i], nodes[j], webPaint);
        }
      }
    }

    // Draw Glass Nodes
    for (int i = 0; i < nodes.length; i++) {
      // Node Shadow
      canvas.drawCircle(nodes[i], 30, Paint()
        ..color = const Color(0xFFD9E021).withValues(alpha: 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20));

      // Node Background (Glass)
      final glassPaint = Paint()
        ..color = const Color(0xFF0A0A0A).withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(nodes[i], 28, glassPaint);

      // Node Border (Gradient)
      final borderPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFD9E021).withValues(alpha: 0.8),
            Colors.white.withValues(alpha: 0.1),
          ],
        ).createShader(Rect.fromCircle(center: nodes[i], radius: 28))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(nodes[i], 28, borderPaint);

      // Node Text (Abstract Icon Representation)
      final textSpan = TextSpan(
        text: labels[i],
        style: const TextStyle(
          color: Colors.white, 
          fontSize: 14, 
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
      );
      final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      textPainter.layout();
      textPainter.paint(canvas, Offset(nodes[i].dx - textPainter.width / 2, nodes[i].dy - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _NeuralNetworkPainter oldDelegate) => true;
}

class _HoverTiltCard extends StatefulWidget {
  final Widget child;
  const _HoverTiltCard({required this.child});

  @override
  State<_HoverTiltCard> createState() => _HoverTiltCardState();
}

class _HoverTiltCardState extends State<_HoverTiltCard> {
  double _x = 0;
  double _y = 0;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() { _isHovered = false; _x = 0; _y = 0; }),
      onHover: (details) {
        final renderBox = context.findRenderObject() as RenderBox;
        final localPosition = renderBox.globalToLocal(details.position);
        final width = renderBox.size.width;
        final height = renderBox.size.height;
        
        setState(() {
          _x = (localPosition.dy - height / 2) / height;
          _y = (localPosition.dx - width / 2) / width;
        });
      },
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(_isHovered ? -_x * 0.15 : 0)
          ..rotateY(_isHovered ? _y * 0.15 : 0)
          ..scale(_isHovered ? 1.03 : 1.0),
        transformAlignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final String suffix;
  final bool isAccent;

  const _StatCard({required this.title, required this.value, this.suffix = '', this.isAccent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.toDouble()),
            duration: const Duration(seconds: 2),
            curve: Curves.easeOutQuart,
            builder: (context, val, child) {
              return Text(
                '${val.toInt()}$suffix',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: isAccent ? const Color(0xFFD9E021) : Colors.white,
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1);
  }
}
