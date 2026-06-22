import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';

class TeamState {
  final String taskSuggestion;
  final List<Map<String, dynamic>> projects;
  final bool isLoading;

  TeamState({
    this.taskSuggestion = '', 
    this.projects = const [],
    this.isLoading = false,
  });

  TeamState copyWith({
    String? taskSuggestion, 
    List<Map<String, dynamic>>? projects,
    bool? isLoading,
  }) {
    return TeamState(
      taskSuggestion: taskSuggestion ?? this.taskSuggestion,
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TeamController extends StateNotifier<TeamState> {
  final AIService _aiService;

  TeamController(this._aiService) : super(TeamState()) {
    refreshProjects();
  }

  Future<void> refreshProjects() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(isLoading: false);
  }

  Future<void> suggestTasks(String project) async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _aiService.generateText(
        "Generate 3 high-priority tasks for a team working on: $project. Keep it extremely concise."
      );
      state = state.copyWith(taskSuggestion: result, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> createProject(String name, String team) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    
    final project = {
      'id': DateTime.now().toString(),
      'name': name,
      'team_name': team,
      'progress': 0.0,
      'created_at': DateTime.now().toIso8601String(),
    };
    
    state = state.copyWith(
      projects: [project, ...state.projects],
      isLoading: false,
    );
  }
}

final teamProvider = StateNotifierProvider<TeamController, TeamState>((ref) {
  return TeamController(ref.watch(aiServiceProvider));
});
