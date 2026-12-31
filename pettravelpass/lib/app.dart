import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/state/app_controller.dart';
import 'core/state/app_scope.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/app_shell.dart';

class PetTravelPassApp extends StatefulWidget {
  const PetTravelPassApp({super.key, this.controller});

  /// Optional injected controller (used in tests or custom bootstrap).
  final AppController? controller;

  @override
  State<PetTravelPassApp> createState() => _PetTravelPassAppState();
}

class _PetTravelPassAppState extends State<PetTravelPassApp> {
  AppController? _controller;
  String? _initError;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller;
    } else {
      _bootstrap();
    }
  }

  Future<void> _bootstrap() async {
    try {
      final controller = await AppController.createDefault();
      if (mounted) {
        setState(() {
          _controller = controller;
          _initError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _initError = error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: _initError == null
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.md),
                        Text('Opening local storage...'),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48),
                        const SizedBox(height: AppSpacing.md),
                        const Text('Could not open local database'),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_initError!, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: () {
                            setState(() => _initError = null);
                            _bootstrap();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    return AppScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.themeMode,
            home: AppShell(
              themeMode: controller.themeMode,
              onThemeModeChanged: controller.setThemeMode,
            ),
          );
        },
      ),
    );
  }
}
