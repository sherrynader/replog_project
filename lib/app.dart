import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'notifiers/theme_notifier.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'MoveMate',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Which of the two themes is used. The switch on Profile changes it.
      themeMode: ref.watch(themeModeProvider),
      routerConfig: appRouter,
    );
  }
}
