import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/ai_service.dart';

class VideoCreatorState {
  final List<Map<String, dynamic>> projects;
  final bool isLoading;
  final String? generatedScript;

  VideoCreatorState({
    this.projects = const [],
    this.isLoading = false,
    this.generatedScript,
  });

  VideoCreatorState copyWith({
    List<Map<String, dynamic>>? projects,
    bool? isLoading,
    String? generatedScript,
  }) {
    return VideoCreatorState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      generatedScript: generatedScript ?? this.generatedScript,
    );
  }
}

class VideoCreatorController extends StateNotifier<VideoCreatorState> {
  final AIService _aiService;
  final _supabase = Supabase.instance.client;

  VideoCreatorController(this._aiService) : super(VideoCreatorState()) {
    refreshProjects();
  }

  Future<void> refreshProjects() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final response = await _supabase
          .from('ai_assets')
          .select()
          .eq('asset_type', 'Video')
          .order('created_at', ascending: false);

      state = state.copyWith(
        projects: List<Map<String, dynamic>>.from(response),
        isLoading: false,
      );
    } catch (e) {
      print('Video Projects Fetch Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> generateScript(String idea) async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _aiService.generateText("Write a high-impact short-form video script for: $idea");
      state = state.copyWith(generatedScript: result, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> saveProject(String title, String script, String voiceover) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not logged in');

      await _supabase.from('ai_assets').insert({
        'user_id': user.id,
        'asset_type': 'Video',
        'prompt': script,
        'asset_url': title, // Storing title temporarily in url field
        'metadata': {'voiceover_name': voiceover, 'title': title},
      });
      
      await refreshProjects();
    } catch (e) {
      print('Video Insert Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }
}

final videoCreatorProvider = StateNotifierProvider<VideoCreatorController, VideoCreatorState>((ref) {
  return VideoCreatorController(ref.watch(aiServiceProvider));
});
