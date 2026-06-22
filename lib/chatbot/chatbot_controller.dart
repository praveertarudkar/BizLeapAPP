import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/ai_service.dart';

class ChatbotState {
  final List<Map<String, dynamic>> bots;
  final List<Map<String, dynamic>> messages;
  final bool isLoading;

  ChatbotState({
    this.bots = const [],
    this.messages = const [],
    this.isLoading = false,
  });

  ChatbotState copyWith({
    List<Map<String, dynamic>>? bots,
    List<Map<String, dynamic>>? messages,
    bool? isLoading,
  }) {
    return ChatbotState(
      bots: bots ?? this.bots,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ChatbotController extends StateNotifier<ChatbotState> {
  final AIService _aiService;
  final _supabase = Supabase.instance.client;

  ChatbotController(this._aiService) : super(ChatbotState()) {
    refreshBots();
  }

  Future<void> refreshBots() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final response = await _supabase
          .from('chatbots')
          .select()
          .order('created_at', ascending: false);

      state = state.copyWith(
        bots: List<Map<String, dynamic>>.from(response),
        isLoading: false,
      );
    } catch (e) {
      print('Chatbot Fetch Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> createBot(String name, String persona) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not logged in');

      await _supabase.from('chatbots').insert({
        'user_id': user.id,
        'bot_name': name,
        'persona': persona,
        'status': 'Online',
      });
      
      await refreshBots();
    } catch (e) {
      print('Chatbot Insert Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> sendMessage(String botId, String content) async {
    final userMessage = {
      'id': DateTime.now().toString(),
      'chatbot_id': botId,
      'role': 'user',
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    };
    
    state = state.copyWith(messages: [...state.messages, userMessage]);

    try {
      final bot = state.bots.firstWhere((b) => b['id'] == botId);
      final botResponse = await _aiService.generateText("You are an AI assistant. Context: ${bot['persona']}. User says: $content");
      
      final botMessage = {
        'id': DateTime.now().toString(),
        'chatbot_id': botId,
        'role': 'bot',
        'content': botResponse,
        'created_at': DateTime.now().toIso8601String(),
      };
      state = state.copyWith(messages: [...state.messages, botMessage]);
    } catch (e) {
      // Handle error
    }
  }
}

final chatbotProvider = StateNotifierProvider<ChatbotController, ChatbotState>((ref) {
  return ChatbotController(ref.watch(aiServiceProvider));
});
