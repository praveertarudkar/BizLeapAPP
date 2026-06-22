import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../motion/motion_constants.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../content/content_studio_screen.dart';
import '../../crm/crm_screen.dart';
import '../../social/social_automation_screen.dart';
import '../../ai/graphic_designer_screen.dart';
import '../../ai/video_creator_screen.dart';
import '../../seo/seo_center_screen.dart';
import '../../website_builder/website_builder_screen.dart';
import '../../chatbot/chatbot_builder_screen.dart';
import '../../settings/team_workspace_screen.dart';
import '../../settings/settings_screen.dart';
import '../../features/auth/locked_screen.dart';
import '../../settings/features/profile_settings_screen.dart';
import '../../settings/features/notification_settings_screen.dart';
import '../../settings/features/security_settings_screen.dart';
import '../../settings/features/ai_model_settings_screen.dart';
import '../../settings/features/system_status_screen.dart';
import '../../settings/brand_kit_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/unauthorized_screen.dart';
import '../../features/developer/developer_dashboard_screen.dart';
import '../../features/subscription/pricing_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'dart:async';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(ref.watch(authProvider.notifier).stream),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      
      final isAuthRoute = state.uri.path == '/login' || state.uri.path == '/signup' || state.uri.path == '/splash' || state.uri.path == '/forgot-password' || state.uri.path == '/otp';
      
      if (authState.isLoading) return null;
      
      if (authState.user == null) {
        return isAuthRoute ? null : '/login';
      }
      
      if (authState.isLocked) {
        return state.uri.path == '/locked' ? null : '/locked';
      }
      
      if (state.uri.path == '/locked' && !authState.isLocked) {
        return '/';
      }
      
      // At this point, we are guaranteed that authState.user != null
      
      if (!authState.user!.profileCompleted) {
        return state.uri.path == '/onboarding' ? null : '/onboarding';
      }
      
      // Role-Based Access Control (RBAC)
      final restrictedAdminRoutes = [
        '/team',
        '/settings/security',
        '/settings/system_status'
      ];
      if (!authState.isDeveloper && restrictedAdminRoutes.contains(state.uri.path)) {
        if (authState.user!.role == 'Employee') {
          return '/unauthorized';
        }
      }
      
      if (isAuthRoute || state.uri.path == '/onboarding') {
        return '/';
      }
      
      return null;
    },
    routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => _buildPremiumTransition(const OnboardingScreen()),
    ),
    GoRoute(
      path: '/otp',
      pageBuilder: (context, state) {
        final extra = state.extra;
        String type = 'email';
        String value = '';
        if (extra is Map<String, dynamic>) {
          type = extra['type'] as String? ?? 'email';
          value = extra['value'] as String? ?? '';
        } else if (extra is String) {
          value = extra;
        }
        return _buildPremiumTransition(OtpScreen(type: type, value: value));
      },
    ),
    GoRoute(
      path: '/signup',
      pageBuilder: (context, state) => _buildPremiumTransition(const SignupScreen()),
    ),
    GoRoute(
      path: '/forgot-password',
      pageBuilder: (context, state) => _buildPremiumTransition(const ForgotPasswordScreen()),
    ),
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => _buildPremiumTransition(const DashboardScreen()),
    ),
    GoRoute(
      path: '/studio',
      pageBuilder: (context, state) => _buildPremiumTransition(const ContentStudioScreen()),
    ),
    GoRoute(
      path: '/social',
      pageBuilder: (context, state) => _buildPremiumTransition(const SocialAutomationScreen()),
    ),
    GoRoute(
      path: '/graphic-designer',
      pageBuilder: (context, state) => _buildPremiumTransition(const GraphicDesignerScreen()),
    ),
    GoRoute(
      path: '/video-creator',
      pageBuilder: (context, state) => _buildPremiumTransition(const VideoCreatorScreen()),
    ),
    GoRoute(
      path: '/crm',
      pageBuilder: (context, state) => _buildPremiumTransition(const CRMScreen()),
    ),
    GoRoute(
      path: '/seo',
      pageBuilder: (context, state) => _buildPremiumTransition(const SEOCenterScreen()),
    ),
    GoRoute(
      path: '/website-builder',
      pageBuilder: (context, state) => _buildPremiumTransition(const WebsiteBuilderScreen()),
    ),
    GoRoute(
      path: '/chatbot',
      pageBuilder: (context, state) => _buildPremiumTransition(const ChatbotBuilderScreen()),
    ),
    GoRoute(
      path: '/team',
      pageBuilder: (context, state) => _buildPremiumTransition(const TeamWorkspaceScreen()),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _buildPremiumTransition(const SettingsScreen()),
    ),
    GoRoute(
      path: '/settings/profile',
      pageBuilder: (context, state) => _buildPremiumTransition(const ProfileSettingsScreen()),
    ),
    GoRoute(
      path: '/settings/notifications',
      pageBuilder: (context, state) => _buildPremiumTransition(const NotificationSettingsScreen()),
    ),
    GoRoute(
      path: '/settings/security',
      pageBuilder: (context, state) => _buildPremiumTransition(const SecuritySettingsScreen()),
    ),
    GoRoute(
      path: '/settings/ai_model',
      pageBuilder: (context, state) => _buildPremiumTransition(const AiModelSettingsScreen()),
    ),
    GoRoute(
      path: '/settings/system_status',
      pageBuilder: (context, state) => _buildPremiumTransition(const SystemStatusScreen()),
    ),
    GoRoute(
      path: '/settings/brand_kit',
      pageBuilder: (context, state) => _buildPremiumTransition(const BrandKitScreen()),
    ),
    GoRoute(
      path: '/locked',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LockedScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    GoRoute(
      path: '/upgrade',
      pageBuilder: (context, state) => _buildPremiumTransition(const PricingScreen()),
    ),
    GoRoute(
      path: '/unauthorized',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const UnauthorizedScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    GoRoute(
      path: '/dev-dashboard',
      pageBuilder: (context, state) => _buildPremiumTransition(const DeveloperDashboardScreen()),
    ),
  ],
  );
});

CustomTransitionPage _buildPremiumTransition(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
        CurveTween(curve: MotionConstants.smoothCurve),
      );
      
      final slideTween = Tween<Offset>(
        begin: const Offset(0.0, 0.1),
        end: Offset.zero,
      ).chain(CurveTween(curve: MotionConstants.premiumCurve));

      final scaleTween = Tween<double>(begin: 0.95, end: 1.0).chain(
        CurveTween(curve: MotionConstants.premiumCurve),
      );

      return FadeTransition(
        opacity: animation.drive(fadeTween),
        child: SlideTransition(
          position: animation.drive(slideTween),
          child: ScaleTransition(
            scale: animation.drive(scaleTween),
            child: child,
          ),
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 600),
    reverseTransitionDuration: const Duration(milliseconds: 400),
  );
}
