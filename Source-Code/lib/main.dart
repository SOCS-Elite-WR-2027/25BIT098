import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'data/local_storage_service.dart';
import 'services/auth_service.dart';
import 'state/trackiva_controller.dart';

// Provide these at build/run time, for example:
// flutter run \
//   --dart-define=SUPABASE_URL=https://your-project.supabase.co \
//   --dart-define=SUPABASE_ANON_KEY=your-public-anon-or-publishable-key
//
// Never put the service_role key in a Flutter app.
const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    runApp(
      const _StartupErrorApp(
        message:
            'Missing Supabase configuration. Run the app with '
            '--dart-define=SUPABASE_URL=<project-url> and '
            '--dart-define=SUPABASE_ANON_KEY=<anon-key>.',
      ),
    );
    return;
  }

  try {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabaseAnonKey,
    );
  } catch (error) {
    runApp(
      _StartupErrorApp(
        message:
            'Supabase could not be initialized. Verify SUPABASE_URL and '
            'SUPABASE_ANON_KEY. Details: $error',
      ),
    );
    return;
  }

  final storage = await LocalStorageService.create();
  final controller = TrackivaController(
    storage: storage,
    authService: SupabaseAuthService(),
  );
  await controller.initialize();
  runApp(TrackivaApp(controller: controller));
}

class _StartupErrorApp extends StatelessWidget {
  final String message;

  const _StartupErrorApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.settings_ethernet_rounded,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Configuration required',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
