import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/app.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders empty studio workspace and opens settings', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: ArtistSketchGridApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gryd'), findsWidgets);
    expect(find.text('Grid'), findsWidgets);
    expect(find.text('Crop'), findsOneWidget);
    expect(find.text('Paper'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('AMOLED Black'), findsOneWidget);
    expect(find.text('Dynamic Color'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);

    final aboutTile =
        find.text('${AppConstants.appName} v${AppConstants.appVersion}');
    await tester.ensureVisible(aboutTile);
    await tester.pumpAndSettle();
    await tester.tap(aboutTile);
    await tester.pumpAndSettle();

    expect(find.text('https://github.com/vishnu-v-m'), findsOneWidget);
    expect(find.text('https://github.com/vishnu-v-m/gryd'), findsOneWidget);
    expect(find.text('https://github.com/vishnu-v-m/gryd/issues'), findsOneWidget);
  });

  testWidgets('renders compact mobile workspace with bottom toolbar', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: ArtistSketchGridApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open Image'), findsOneWidget);
    expect(find.text('Grid'), findsOneWidget);
    expect(find.text('Crop'), findsOneWidget);
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Fit'), findsOneWidget);
  });
}
