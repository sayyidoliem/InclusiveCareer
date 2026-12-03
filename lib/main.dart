import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/supabase_config.dart';
import 'data/job_repository.dart';
import 'data/supabase_job_repository.dart';
import 'state/accessibility_controller.dart';
import 'state/job_catalog.dart';
import 'state/language_controller.dart';
import 'state/user_data_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const supabaseConfig = SupabaseConfig.fromEnvironment;
  if (supabaseConfig.hasPartialConfiguration) {
    throw StateError(
      'Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY, or leave both unset.',
    );
  }

  final JobRepository jobRepository;
  if (supabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: supabaseConfig.url,
      publishableKey: supabaseConfig.publishableKey,
    );
    jobRepository = SupabaseJobRepository(Supabase.instance.client);
  } else {
    jobRepository = const SampleJobRepository();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccessibilityController(prefs)),
        ChangeNotifierProvider(create: (_) => LanguageController(prefs)),
        ChangeNotifierProvider(create: (_) => UserDataController(prefs)),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => JobCatalog(jobRepository)..load(),
        ),
      ],
      child: const InclusiveCareerApp(),
    ),
  );
}
