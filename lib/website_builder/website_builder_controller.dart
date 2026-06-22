import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ai_service.dart';

class WebsiteState {
  final String heroHeadline;
  final String heroSubheadline;
  final List<Map<String, dynamic>> userWebsites;
  final List<Map<String, dynamic>> blocks;
  final bool isLoading;

  WebsiteState({
    this.heroHeadline = 'Build Your Future with AI',
    this.heroSubheadline = 'The most advanced marketing OS ever built.',
    this.userWebsites = const [],
    this.blocks = const [],
    this.isLoading = false,
  });

  WebsiteState copyWith({
    String? heroHeadline, 
    String? heroSubheadline, 
    List<Map<String, dynamic>>? userWebsites,
    List<Map<String, dynamic>>? blocks,
    bool? isLoading,
  }) {
    return WebsiteState(
      heroHeadline: heroHeadline ?? this.heroHeadline,
      heroSubheadline: heroSubheadline ?? this.heroSubheadline,
      userWebsites: userWebsites ?? this.userWebsites,
      blocks: blocks ?? this.blocks,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WebsiteController extends StateNotifier<WebsiteState> {
  final AIService _aiService;

  WebsiteController(this._aiService) : super(WebsiteState()) {
    refreshWebsites();
  }

  Future<void> refreshWebsites() async {
    state = state.copyWith(isLoading: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final websitesStr = prefs.getString('websites_data');
      List<Map<String, dynamic>> loadedWebsites = [];
      
      if (websitesStr != null) {
        final decoded = jsonDecode(websitesStr) as List<dynamic>;
        loadedWebsites = decoded.cast<Map<String, dynamic>>().toList();
      } else {
        loadedWebsites = [
          {'id': '1', 'name': 'My First Site', 'status': 'Published'}
        ];
        prefs.setString('websites_data', jsonEncode(loadedWebsites));
      }

      state = state.copyWith(
        userWebsites: loadedWebsites,
        isLoading: false,
      );
    } catch (e) {
      print('Websites Fetch Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  void addBlock(String type) {
    final newBlock = {'id': DateTime.now().millisecondsSinceEpoch.toString(), 'type': type};
    state = state.copyWith(blocks: [...state.blocks, newBlock]);
  }

  void removeBlock(String id) {
    state = state.copyWith(blocks: state.blocks.where((b) => b['id'] != id).toList());
  }

  void reorderBlocks(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final items = List<Map<String, dynamic>>.from(state.blocks);
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    state = state.copyWith(blocks: items);
  }

  Future<void> generateCopy(String businessType) async {
    state = state.copyWith(isLoading: true);
    try {
      final headline = await _aiService.generateText(
        "Generate a professional 5-word hero headline for a $businessType website."
      );
      final subheadline = await _aiService.generateText(
        "Generate a professional one-sentence subheadline for a $businessType website."
      );
      state = state.copyWith(
        heroHeadline: headline.replaceAll('"', ''),
        heroSubheadline: subheadline.replaceAll('"', ''),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> saveWebsite(String name) async {
    state = state.copyWith(isLoading: true);
    try {
      final newSite = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': name,
        'status': 'Published',
      };
      
      final updatedSites = [newSite, ...state.userWebsites];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('websites_data', jsonEncode(updatedSites));
      
      state = state.copyWith(
        userWebsites: updatedSites,
        blocks: [], // Clear builder on save
        isLoading: false,
      );
    } catch (e) {
      print('Website Insert Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }
}

final websiteProvider = StateNotifierProvider<WebsiteController, WebsiteState>((ref) {
  return WebsiteController(ref.watch(aiServiceProvider));
});
