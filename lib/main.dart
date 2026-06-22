import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/router.dart';
import 'core/theme/theme_controller.dart';
import 'package:flutter/services.dart';
import 'widgets/command_palette_overlay.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/cache_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // Configure URL Strategy for Web
  
  final prefs = await SharedPreferences.getInstance();

  try {
    await Supabase.initialize(
      url: 'https://ggrqqygezwabnwtynfhw.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdncnFxeWdlendhYm53dHluZmh3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE2Nzk0MDEsImV4cCI6MjA5NzI1NTQwMX0.QUbNTmiB7mQUfRqyH93qndrFofeyjbO3bIooa8Twn6E',
    );
  } catch (e, stack) {
    debugPrint('Supabase Initialization Error: $e\n$stack');
  }

  FlutterError.onError = (details) {
    debugPrint('Flutter Error: ${details.exception}');
  };

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const BizLeapApp(),
    ),
  );
}

class BizLeapApp extends ConsumerStatefulWidget {
  const BizLeapApp({super.key});

  @override
  ConsumerState<BizLeapApp> createState() => _BizLeapAppState();
}

class _BizLeapAppState extends ConsumerState<BizLeapApp> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyK) {
      if (HardwareKeyboard.instance.isMetaPressed || HardwareKeyboard.instance.isControlPressed) {
        final context = rootNavigatorKey.currentContext;
        if (context != null) {
          CommandPaletteOverlay.show(context);
        }
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeState = ref.watch(themeProvider);
    
    return MaterialApp.router(
      title: 'BizLeap AI OS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeState.themeMode,
      routerConfig: router,
    );
  }
}
