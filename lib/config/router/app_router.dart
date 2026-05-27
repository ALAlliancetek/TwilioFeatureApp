// lib/config/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/config/router/app_routes.dart';
import 'package:twilio_feature_app/features/auth/presentation/pages/login_page.dart';
import 'package:twilio_feature_app/features/auth/presentation/pages/register_page.dart';
import 'package:twilio_feature_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:twilio_feature_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:twilio_feature_app/features/video_call/presentation/pages/video_call_page.dart';
import 'package:twilio_feature_app/features/voice_call/presentation/pages/voice_call_page.dart';
import 'package:twilio_feature_app/features/settings/presentation/pages/settings_page.dart';
import 'package:twilio_feature_app/shared/widgets/error_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    errorBuilder: (context, state) => ErrorPage(error: state.error.toString()),
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull?.isAuthenticated ?? false;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.videoCall,
        name: AppRoutes.videoCallName,
        builder: (context, state) {
          final roomName = state.uri.queryParameters['roomName'] ?? '';
          final token = state.uri.queryParameters['token'] ?? '';
          return VideoCallPage(roomName: roomName, token: token);
        },
      ),
      GoRoute(
        path: AppRoutes.voiceCall,
        name: AppRoutes.voiceCallName,
        builder: (context, state) {
          final to = state.uri.queryParameters['to'] ?? '';
          return VoiceCallPage(to: to);
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settingsName,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});

