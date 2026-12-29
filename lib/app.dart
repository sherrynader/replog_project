import 'package:flutter/material.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'MoveMate',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
