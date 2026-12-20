import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/app.dart';
import 'package:gryd/core/utils/desktop_window_service.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DesktopWindowService.initialize();

  runApp(
    const ProviderScope(
      child: ArtistSketchGridApp(),
    ),
  );
}
