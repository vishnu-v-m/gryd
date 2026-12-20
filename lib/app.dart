import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/theme/app_theme.dart';
import 'package:gryd/features/settings/application/settings_notifier.dart';
import 'package:gryd/features/settings/domain/app_settings.dart';
import 'package:gryd/features/workspace/presentation/workspace_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Root Material 3 application shell with ThemeMode, AMOLED Pure Black mode,
/// and optional Android 12+ / Desktop dynamic color.
class ArtistSketchGridApp extends ConsumerWidget {
  const ArtistSketchGridApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final themeMode = switch (settings.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark || AppThemeMode.amoled => ThemeMode.dark,
    };

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        final useDynamic = settings.useDynamicColor;
        final lightTheme = AppTheme.light(
          dynamicScheme: useDynamic ? lightDynamic : null,
        );
        final darkTheme = settings.themeMode == AppThemeMode.amoled
            ? AppTheme.amoled(
                dynamicScheme: useDynamic ? darkDynamic : null,
              )
            : AppTheme.dark(
                dynamicScheme: useDynamic ? darkDynamic : null,
              );

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          home: const WorkspaceScreen(),
        );
      },
    );
  }
}
