import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/ai_service.dart';

class SocialState {
  final String generatedCaption;
  final List<Map<String, dynamic>> accounts;
  final List<Map<String, dynamic>> queue;
  final bool isLoading;

  SocialState({
    this.generatedCaption = '', 
    this.accounts = const [],
    this.queue = const [],
    this.isLoading = false,
  });

  SocialState copyWith({
    String? generatedCaption, 
    List<Map<String, dynamic>>? accounts,
    List<Map<String, dynamic>>? queue,
    bool? isLoading,
  }) {
    return SocialState(
      generatedCaption: generatedCaption ?? this.generatedCaption,
      accounts: accounts ?? this.accounts,
      queue: queue ?? this.queue,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SocialController extends StateNotifier<SocialState> {
  final AIService _aiService;
  final _supabase = Supabase.instance.client;

  SocialController(this._aiService) : super(SocialState()) {
    refreshAll();
  }

  Future<void> refreshAll() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final response = await _supabase
          .from('social_queue')
          .select()
          .order('scheduled_at', ascending: true);

      state = state.copyWith(
        queue: List<Map<String, dynamic>>.from(response),
        isLoading: false,
      );
    } catch (e) {
      print('Social Fetch Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> generateCaption(String topic) async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _aiService.generateText(
        "Generate a viral social media caption with hashtags for: $topic"
      );
      state = state.copyWith(generatedCaption: result, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> generateCalendar(String niche) async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _aiService.generateText(
        "Generate a 7-day content calendar for a $niche business."
      );
      // In offline mode, result is a JSON string. We can parse it and add to queue.
      // We will just store it in generatedCaption to display it for now.
      state = state.copyWith(generatedCaption: result, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> schedulePost(String content, List<String> platforms) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not logged in');

      await _supabase.from('social_queue').insert({
        'user_id': user.id,
        'content': content,
        'platforms': platforms,
        'scheduled_at': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'status': 'Scheduled',
      });
      
      await refreshAll();
    } catch (e) {
      print('Social Insert Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> toggleAccount(String platform, bool connect) async {
    if (connect) {
      final account = {
        'id': DateTime.now().toString(),
        'platform': platform,
        'username': '@bizleap_official',
        'is_connected': true,
      };
      state = state.copyWith(accounts: [...state.accounts, account]);
    } else {
      state = state.copyWith(
        accounts: state.accounts.where((a) => a['platform'] != platform).toList(),
      );
    }
  }
}

final socialProvider = StateNotifierProvider<SocialController, SocialState>((ref) {
  return SocialController(ref.watch(aiServiceProvider));
});
