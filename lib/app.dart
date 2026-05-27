// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/config/router/app_router.dart';
import 'package:twilio_feature_app/providers/theme_provider.dart';
import 'package:twilio_feature_app/shared/themes/app_theme.dart';

class TwilioFeatureApp extends ConsumerWidget {
  const TwilioFeatureApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Twilio Feature App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

