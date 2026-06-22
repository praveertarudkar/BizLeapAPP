class DashboardStats {
  final String revenue;
  final String leads;
  final String engagement;
  final String aiInsights;
  final String revenueTrend;
  final String leadsTrend;
  final String engagementTrend;

  DashboardStats({
    required this.revenue,
    required this.leads,
    required this.engagement,
    required this.aiInsights,
    required this.revenueTrend,
    required this.leadsTrend,
    required this.engagementTrend,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      revenue: json['revenue'] ?? '0',
      leads: json['leads'] ?? '0',
      engagement: json['engagement'] ?? '0',
      aiInsights: json['ai_insights'] ?? '0',
      revenueTrend: json['revenue_trend'] ?? '0%',
      leadsTrend: json['leads_trend'] ?? '0%',
      engagementTrend: json['engagement_trend'] ?? '0%',
    );
  }
}
