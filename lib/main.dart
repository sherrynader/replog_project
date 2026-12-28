import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/supabase_config.dart';

Future<void> main() async {
  // Flutter must be ready before Supabase reads the saved login session
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  // ProviderScope holds the state of every Notifier in the app
  runApp(const ProviderScope(child: MyApp()));
}
