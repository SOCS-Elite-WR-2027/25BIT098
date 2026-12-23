import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/login/login_screen.dart';
import 'screens/shell/app_shell.dart';
import 'state/trackiva_controller.dart';

class TrackivaApp extends StatelessWidget {
  final TrackivaController controller;

  const TrackivaApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: controller.isSignedIn
              ? AppShell(controller: controller)
              : LoginScreen(controller: controller),
        );
      },
    );
  }
}
