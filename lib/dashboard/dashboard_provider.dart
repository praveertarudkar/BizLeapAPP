import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';
import 'dashboard_stats_model.dart';

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  
  return DashboardStats(
    revenue: '₹1,24,500',
    leads: '1,240',
    engagement: '85.4K',
    aiInsights: '24',
    revenueTrend: '+12.5%',
    leadsTrend: '+18.2%',
    engagementTrend: '+5.4%',
  );
});

final aiInsightsProvider = FutureProvider<String>((ref) async {
  final stats = await ref.watch(dashboardStatsProvider.future);
  final aiService = ref.watch(aiServiceProvider);
  
  final prompt = "Given these marketing stats: Revenue ${stats.revenue}, Leads ${stats.leads}, Engagement ${stats.engagement}. Provide a single sentence professional AI insight for the business owner.";
  
  return await aiService.generateText(prompt);
});
