import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/glass_card.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';
import '../widgets/brand_top_bar.dart';
import '../widgets/main_bottom_nav_bar.dart';
import 'dashboard_provider.dart';
import 'dashboard_stats_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/walkthrough_service.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const BrandTopBar(title: 'Dashboard'),
      drawer: const Drawer(child: MainSidebar()),
      body: const _DashboardContent(),
      bottomNavigationBar: ResponsiveLayout.isMobile(context) ? const MainBottomNavBar() : null,
    );
  }
}
class _DashboardContent extends ConsumerStatefulWidget {
  const _DashboardContent();

  @override
  ConsumerState<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends ConsumerState<_DashboardContent> {
  final GlobalKey _statsKey = GlobalKey();
  final GlobalKey _welcomeKey = GlobalKey();
  final GlobalKey _chartKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        WalkthroughService.instance.startWalkthrough(context, [
          WalkthroughStep(
            key: _welcomeKey,
            title: 'Welcome to BizLeap AI',
            description: 'This is your central command center. Let\'s take a quick tour of your new AI-powered workspace.',
          ),
          WalkthroughStep(
            key: _statsKey,
            title: 'Real-Time Metrics',
            description: 'Monitor your key business metrics here. These update instantly as your AI agents complete tasks.',
          ),
          WalkthroughStep(
            key: _chartKey,
            title: 'Sales Overview',
            description: 'Track your growth trajectory with beautiful visualizations.',
          ),
        ]);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
      ),
      child: Stack(
        children: [
          // BIZLEAP Watermark
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'BIZLEAP',
                style: TextStyle(
                  fontSize: 220,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 20,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white.withValues(alpha: 0.02) 
                      : Colors.black.withValues(alpha: 0.02),
                  height: 1.0,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Stat Cards
                Container(
                  key: _statsKey,
                  child: statsAsync.when(
                    data: (stats) => _buildStatsRow(context, stats),
                    loading: () => const LinearProgressIndicator(color: AppColors.primary, backgroundColor: Colors.transparent),
                    error: (err, _) => Text('Error loading data: $err'),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Row 2: Welcome Card & Radial Charts
                _buildMiddleRow(context, ref),
                const SizedBox(height: 24),
                
                // Row 3: Line Chart & Bar Chart
                Container(
                  key: _chartKey,
                  child: _buildBottomRow(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, DashboardStats stats) {
    return LayoutBuilder(builder: (context, constraints) {
      bool isSmall = constraints.maxWidth < 800;
      bool isMobile = constraints.maxWidth < 500;
      int count = isMobile ? 1 : (isSmall ? 2 : 4);
      
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: count,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          mainAxisExtent: 110, // Fixed height instead of aspect ratio
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0: return _StatCard(title: "Today's Revenue", value: "\$53,000", trend: "+55%", icon: LucideIcons.wallet, delay: 100.ms);
            case 1: return _StatCard(title: "Today's Users", value: "2,300", trend: "+5%", icon: LucideIcons.users, delay: 200.ms);
            case 2: return _StatCard(title: "New Clients", value: "+3,052", trend: "-14%", icon: LucideIcons.file_text, delay: 300.ms, isNegative: true);
            case 3: return _StatCard(title: "Total Sales", value: "\$173,000", trend: "+8%", icon: LucideIcons.shopping_cart, delay: 400.ms);
            default: return const SizedBox.shrink();
          }
        },
      );
    });
  }

  Widget _buildMiddleRow(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 1000) {
        return Row(
          children: [
            Expanded(flex: 3, child: Container(key: _welcomeKey, child: _buildWelcomeCard(ref))),
            const SizedBox(width: 24),
            Expanded(flex: 1, child: _RadialProgressCard(title: 'Satisfaction Rate', subtitle: 'From all projects', percentage: 95, color: AppColors.primary, delay: 600.ms)),
            const SizedBox(width: 24),
            Expanded(flex: 1, child: _RadialProgressCard(title: 'Referral Tracking', subtitle: 'Invited 145 people', percentage: 72, color: AppColors.success, delay: 700.ms)),
          ],
        );
      } else if (constraints.maxWidth > 650) {
        return Column(
          children: [
            Container(key: _welcomeKey, child: _buildWelcomeCard(ref)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _RadialProgressCard(title: 'Satisfaction', subtitle: 'All projects', percentage: 95, color: AppColors.primary, delay: 600.ms)),
                const SizedBox(width: 16),
                Expanded(child: _RadialProgressCard(title: 'Referrals', subtitle: 'Invited 145', percentage: 72, color: AppColors.success, delay: 700.ms)),
              ],
            )
          ],
        );
      } else {
        return Column(
          children: [
            Container(key: _welcomeKey, child: _buildWelcomeCard(ref)),
            const SizedBox(height: 24),
            _RadialProgressCard(title: 'Satisfaction', subtitle: 'All projects', percentage: 95, color: AppColors.primary, delay: 600.ms),
            const SizedBox(height: 24),
            _RadialProgressCard(title: 'Referrals', subtitle: 'Invited 145', percentage: 72, color: AppColors.success, delay: 700.ms),
          ],
        );
      }
    });
  }

  Widget _buildBottomRow(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 1000) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _buildLineChartCard()),
            const SizedBox(width: 24),
            Expanded(flex: 1, child: _buildBarChartCard()),
          ],
        );
      } else {
        return Column(
          children: [
            _buildLineChartCard(),
            const SizedBox(height: 24),
            _buildBarChartCard(),
          ],
        );
      }
    });
  }

  Widget _buildWelcomeCard(WidgetRef ref) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final user = ref.watch(authProvider).user;
      final userName = user?.isGuest == true ? 'Guest' : (user?.fullName?.split(' ').first ?? 'User');

    return Animate(
      child: GlassCard(
        padding: EdgeInsets.zero,
        animate: false,
        child: Container(
          height: 280,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?q=80&w=2564&auto=format&fit=crop'),
              fit: BoxFit.cover,
              opacity: 0.7,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.9),
                  Colors.transparent,
                ],
              ),
            ),
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Text(userName, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1)),
                const SizedBox(height: 16),
                const Text('Glad to see you again!\nAsk me anything.', style: TextStyle(color: Colors.white60, fontSize: 15, height: 1.5)),
                const Spacer(),
                Row(
                  children: [
                    const Text('Tap to record', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).fadeIn(delay: 500.ms).slideY(begin: 0.05);
    });
  }

  Widget _buildLineChartCard() {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Animate(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        animate: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sales overview', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(text: '(+5) more ', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13)),
                  TextSpan(text: 'in 2026', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.white.withValues(alpha: 0.05), strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final style = TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 12, fontWeight: FontWeight.bold);
                          final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep'];
                          if (value.toInt() >= 0 && value.toInt() < months.length) {
                            return SideTitleWidget(meta: meta, space: 10, child: Text(months[value.toInt()], style: style));
                          }
                          return Container();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 100,
                        getTitlesWidget: (value, meta) {
                          if (value == 0) return Container();
                          return Text('${value.toInt()}', style: TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 12, fontWeight: FontWeight.bold));
                        },
                        reservedSize: 40,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 8,
                  minY: 0,
                  maxY: 500,
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 300), FlSpot(1, 100), FlSpot(2, 200),
                        FlSpot(3, 150), FlSpot(4, 300), FlSpot(5, 200),
                        FlSpot(6, 400), FlSpot(7, 250), FlSpot(8, 450),
                      ],
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: AppColors.primary,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.3),
                            AppColors.primary.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (List<LineBarSpot> touchedSpots) {
                        return touchedSpots.map((LineBarSpot touchedSpot) {
                          return LineTooltipItem(
                            '${touchedSpot.y.toInt()}',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).fadeIn(delay: 800.ms).slideY(begin: 0.05);
    });
  }

  Widget _buildBarChartCard() {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Animate(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        animate: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Users', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(text: '(+23) ', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13)),
                  TextSpan(text: 'than last week', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _makeBar(context, 0, 40), _makeBar(context, 1, 80), _makeBar(context, 2, 50),
                    _makeBar(context, 3, 90), _makeBar(context, 4, 70), _makeBar(context, 5, 100),
                    _makeBar(context, 6, 60), _makeBar(context, 7, 30), _makeBar(context, 8, 85),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).fadeIn(delay: 900.ms).slideY(begin: 0.05);
    });
  }

  BarChartGroupData _makeBar(BuildContext context, int x, double y) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isDark ? Colors.white : AppColors.primary,
          width: 8,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String trend;
  final IconData icon;
  final Duration delay;
  final bool isNegative;

  const _StatCard({
    required this.title,
    required this.value,
    required this.trend,
    required this.icon,
    required this.delay,
    this.isNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Animate(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        animate: false,
        useHoverScale: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(value, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(trend, style: TextStyle(color: isNegative ? Colors.redAccent : AppColors.success, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    ).fadeIn(delay: delay).slideY(begin: 0.1);
  }
}

class _RadialProgressCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double percentage;
  final Color color;
  final Duration delay;

  const _RadialProgressCard({
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Animate(
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        animate: false,
        child: Container(
          height: 224, // Matches welcome card height closely after padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13)),
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: 10,
                        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                        color: color,
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${percentage.toInt()}%', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 24, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Icon(Icons.sentiment_satisfied_alt, size: 20, color: isDark ? Colors.white54 : Colors.black45),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    ).fadeIn(delay: delay).slideY(begin: 0.1);
  }
}
