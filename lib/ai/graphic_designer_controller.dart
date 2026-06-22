import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/ai_service.dart';

class GraphicDesignerState {
  final List<Map<String, dynamic>> gallery;
  final bool isLoading;
  final String? latestImageUrl;

  GraphicDesignerState({this.gallery = const [], this.isLoading = false, this.latestImageUrl});

  GraphicDesignerState copyWith({List<Map<String, dynamic>>? gallery, bool? isLoading, String? latestImageUrl}) {
    return GraphicDesignerState(
      gallery: gallery ?? this.gallery,
      isLoading: isLoading ?? this.isLoading,
      latestImageUrl: latestImageUrl ?? this.latestImageUrl,
    );
  }
}

class GraphicDesignerController extends StateNotifier<GraphicDesignerState> {
  final AIService _aiService;
  final _supabase = Supabase.instance.client;

  GraphicDesignerController(this._aiService) : super(GraphicDesignerState()) {
    refreshGallery();
  }

  Future<void> refreshGallery() async {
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
          .eq('asset_type', 'Image')
          .order('created_at', ascending: false);

      final allAssets = List<Map<String, dynamic>>.from(response);
      final validAssets = allAssets.where((asset) {
        final url = asset['asset_url'] as String? ?? '';
        // Hide localhost errors AND hide the broken URLs caused by the $encodedPrompt bug
        return !url.contains('localhost') && 
               !url.contains('127.0.0.1') && 
               !url.contains('\$encodedPrompt');
      }).toList();

      state = state.copyWith(
        gallery: validAssets,
        isLoading: false,
      );
    } catch (e) {
      print('Assets Fetch Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> generateAndSave(String prompt, String style) async {
    if (prompt.isEmpty) return;
    
    state = state.copyWith(isLoading: true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not logged in');

      final imageUrl = await _aiService.generateImage("$prompt, style: $style");
      
      await _supabase.from('ai_assets').insert({
        'user_id': user.id,
        'asset_type': 'Image',
        'prompt': prompt,
        'asset_url': imageUrl,
        'metadata': {'style': style},
      });
      
      state = state.copyWith(latestImageUrl: imageUrl);
      await refreshGallery();
    } catch (e) {
      print('Asset Insert Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }
}

final graphicDesignerProvider = StateNotifierProvider<GraphicDesignerController, GraphicDesignerState>((ref) {
  return GraphicDesignerController(ref.watch(aiServiceProvider));
});
