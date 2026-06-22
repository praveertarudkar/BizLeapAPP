import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState {
  final ThemeMode themeMode;
  final double glassIntensity;

  ThemeState({
    this.themeMode = ThemeMode.dark,
    this.glassIntensity = 1.0,
  });

  ThemeState copyWith({
    ThemeMode? themeMode,
    double? glassIntensity,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      glassIntensity: glassIntensity ?? this.glassIntensity,
    );
  }
}

class ThemeController extends StateNotifier<ThemeState> {
  ThemeController() : super(ThemeState()) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final isLight = prefs.getBool('isLightMode') ?? false;
    final intensity = prefs.getDouble('glassIntensity') ?? 1.0;
    
    state = state.copyWith(
      themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
      glassIntensity: intensity,
    );
  }

  Future<void> toggleThemeMode(bool isLight) async {
    state = state.copyWith(themeMode: isLight ? ThemeMode.light : ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLightMode', isLight);
  }

  Future<void> setGlassIntensity(double intensity) async {
    state = state.copyWith(glassIntensity: intensity);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('glassIntensity', intensity);
  }
}

final themeProvider = StateNotifierProvider<ThemeController, ThemeState>((ref) {
  return ThemeController();
});
