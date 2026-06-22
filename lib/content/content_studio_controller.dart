import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';

class ContentStudioState {
  final String generatedContent;
  final bool isLoading;
  final String? error;
  final List<Map<String, dynamic>> history;

  ContentStudioState({
    this.generatedContent = '',
    this.isLoading = false,
    this.error,
    this.history = const [],
  });

  ContentStudioState copyWith({
    String? generatedContent,
    bool? isLoading,
    String? error,
    List<Map<String, dynamic>>? history,
  }) {
    return ContentStudioState(
      generatedContent: generatedContent ?? this.generatedContent,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      history: history ?? this.history,
    );
  }
}

class ContentStudioController extends StateNotifier<ContentStudioState> {
  final AIService _aiService;

  ContentStudioController(this._aiService) : super(ContentStudioState()) {
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(isLoading: false);
  }

  Future<void> generateContent(String prompt) async {
    if (prompt.isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _aiService.generateText(prompt);
      
      final content = {
        'id': DateTime.now().toString(),
        'content_type': 'social_post',
        'prompt': prompt,
        'result': result,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      state = state.copyWith(
        generatedContent: result, 
        isLoading: false,
        history: [content, ...state.history],
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = ContentStudioState(history: state.history);
  }
}

final contentStudioProvider = StateNotifierProvider<ContentStudioController, ContentStudioState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ContentStudioController(aiService);
});
