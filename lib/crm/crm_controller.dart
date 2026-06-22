import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ai_service.dart';

class CRMState {
  final String leadInsight;
  final bool isLoading;
  final List<Map<String, dynamic>> contacts;
  final List<Map<String, dynamic>> deals;

  CRMState({
    this.leadInsight = '', 
    this.isLoading = false, 
    this.contacts = const [],
    this.deals = const [],
  });

  CRMState copyWith({
    String? leadInsight, 
    bool? isLoading, 
    List<Map<String, dynamic>>? contacts,
    List<Map<String, dynamic>>? deals,
  }) {
    return CRMState(
      leadInsight: leadInsight ?? this.leadInsight,
      isLoading: isLoading ?? this.isLoading,
      contacts: contacts ?? this.contacts,
      deals: deals ?? this.deals,
    );
  }
}

class CRMController extends StateNotifier<CRMState> {
  final AIService _aiService;

  CRMController(this._aiService) : super(CRMState()) {
    refreshData();
  }

  Future<void> refreshData() async {
    state = state.copyWith(isLoading: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final dealsStr = prefs.getString('crm_deals');
      List<Map<String, dynamic>> loadedDeals = [];
      
      if (dealsStr != null) {
        final List<dynamic> decoded = jsonDecode(dealsStr);
        loadedDeals = decoded.cast<Map<String, dynamic>>().toList();
      } else {
        // Load mock data if empty
        loadedDeals = [
          {'id': '1', 'deal_name': 'Website Redesign', 'value': 5000.0, 'stage': 'Lead'},
          {'id': '2', 'deal_name': 'Mobile App', 'value': 12000.0, 'stage': 'Negotiation'},
          {'id': '3', 'deal_name': 'SEO Optimization', 'value': 3000.0, 'stage': 'Lead'},
          {'id': '4', 'deal_name': 'Marketing Campaign', 'value': 8500.0, 'stage': 'Won'},
          {'id': '5', 'deal_name': 'Cloud Migration', 'value': 25000.0, 'stage': 'Lost'},
        ];
        prefs.setString('crm_deals', jsonEncode(loadedDeals));
      }

      state = state.copyWith(
        contacts: [], // Keep empty for now as requested
        deals: loadedDeals,
        isLoading: false,
      );
    } catch (e) {
      print('CRM Load Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _saveDeals(List<Map<String, dynamic>> deals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('crm_deals', jsonEncode(deals));
  }

  Future<void> addNewContact({
    required String name,
    required String email,
    required String company,
  }) async {
    // Left unimplemented for offline MVP
  }

  Future<void> addNewDeal({
    required String title,
    required double value,
    String? contactId,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final newDeal = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'deal_name': title,
        'value': value,
        'contact_id': contactId,
        'stage': 'Lead',
      };
      
      final updatedDeals = [...state.deals, newDeal];
      await _saveDeals(updatedDeals);
      
      state = state.copyWith(
        deals: updatedDeals,
        isLoading: false,
      );
    } catch (e) {
      print('CRM Insert Deal Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> analyzeLead(dynamic dealInput) async {
    state = state.copyWith(isLoading: true);
    try {
      // The old dealInput could be a string or map. If it's a map, handle correctly.
      String dealName = 'Unknown Deal';
      String stage = 'Unknown Stage';
      double value = 0;
      
      if (dealInput is Map<String, dynamic>) {
        dealName = dealInput['deal_name'] ?? 'Unknown Deal';
        stage = dealInput['stage'] ?? 'Unknown Stage';
        value = (dealInput['value'] ?? 0).toDouble();
      } else if (dealInput is String) {
        dealName = dealInput;
      }
      
      final result = await _aiService.generateText(
        "Act as an expert Sales Director. Analyze this deal: Name: $dealName, Stage: $stage, Value: \$$value. Provide a highly strategic, 3-step action plan (using bullet points) on exactly what the sales rep should do next to successfully close this deal."
      );
      state = state.copyWith(leadInsight: result, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, leadInsight: "Failed to analyze deal: $e");
    }
  }

  Future<void> updateDealStage(String dealId, String newStage) async {
    try {
      final currentDeals = List<Map<String, dynamic>>.from(state.deals);
      final index = currentDeals.indexWhere((d) => d['id'] == dealId);
      if (index != -1) {
        currentDeals[index] = {...currentDeals[index], 'stage': newStage};
        
        // Save to SharedPreferences
        await _saveDeals(currentDeals);
        
        // Optimistic update
        state = state.copyWith(deals: currentDeals);
      }
    } catch (e) {
      print('Update Deal Error: $e');
      await refreshData();
    }
  }
}

final crmProvider = StateNotifierProvider<CRMController, CRMState>((ref) {
  return CRMController(ref.watch(aiServiceProvider));
});
