import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';

class SeoState {
  final List<Map<String, dynamic>> history;
  final bool isLoading;
  final String? lastAuditResult;

  SeoState({
    this.history = const [],
    this.isLoading = false,
    this.lastAuditResult,
  });

  SeoState copyWith({
    List<Map<String, dynamic>>? history,
    bool? isLoading,
    String? lastAuditResult,
  }) {
    return SeoState(
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      lastAuditResult: lastAuditResult ?? this.lastAuditResult,
    );
  }
}

class SeoController extends StateNotifier<SeoState> {
  final AIService _aiService;

  SeoController(this._aiService) : super(SeoState()) {
    refreshHistory();
  }

  Future<void> refreshHistory() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(isLoading: false);
  }

  Future<void> performAudit(String url) async {
    if (url.isEmpty) return;
    
    state = state.copyWith(isLoading: true);
    try {
      final result = await _aiService.analyzeSEO(url);
      
      final audit = {
        'id': DateTime.now().toString(),
        'website_url': url,
        'overall_score': 85,
        'technical_insight': result,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      state = state.copyWith(
        lastAuditResult: result, 
        isLoading: false,
        history: [audit, ...state.history],
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final seoProvider = StateNotifierProvider<SeoController, SeoState>((ref) {
  return SeoController(ref.watch(aiServiceProvider));
});
