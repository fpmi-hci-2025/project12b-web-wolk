import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'core/di/service_locator.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  // Initialize dependency injection
  // Set useApi: true to enable API endpoints (hybrid mode: API + Mock)
  // Set useApi: false to use only Mock repository
  sl.setup(useApi: true);
  
  developer.log(
    '🚀 App initialized with ${sl.networkRepository.runtimeType}',
    name: 'Main',
  );

  runApp(const YazichOKApp());
}

class YazichOKApp extends StatelessWidget {
  const YazichOKApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'yazichOK - Language Learning',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router(),
    );
  }
}