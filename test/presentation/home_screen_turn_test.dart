import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fabula_tcg_app/presentation/components/rotatable_player_zone.dart';
import 'package:fabula_tcg_app/presentation/screens/home_screen.dart';

void main() {
  Widget createTestWidget() {
    return const ProviderScope(
      child: MaterialApp(
        home: HomeScreen(),
      ),
    );
  }

  group('HomeScreen Central Toolbar & Turn Controls', () {
    testWidgets('renders initial turn counter TURNO 1 with J1 active',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('TURNO 1'), findsOneWidget);
      expect(find.text('J1'), findsOneWidget);
      expect(find.text('Passar p/ J2'), findsOneWidget);
    });

    testWidgets('stream mode webcam toggle button has been removed',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.videocam), findsNothing);
      expect(find.byIcon(Icons.videocam_off_outlined), findsNothing);
    });

    testWidgets(
        'individual dashboards do not have separate Próx. Turno buttons',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Próx. Turno'), findsNothing);
    });

    testWidgets('tapping unified Next Turn button alternates active player',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap Passar p/ J2
      await tester.tap(find.text('Passar p/ J2'));
      await tester.pumpAndSettle();

      // Now active player is J2, button text becomes Passar p/ J1
      expect(find.text('TURNO 1'), findsOneWidget);
      expect(find.text('J2'), findsOneWidget);
      expect(find.text('Passar p/ J1'), findsOneWidget);

      // Tap Passar p/ J1 -> Completes round, increments to TURNO 2
      await tester.tap(find.text('Passar p/ J1'));
      await tester.pumpAndSettle();

      expect(find.text('TURNO 2'), findsOneWidget);
      expect(find.text('J1'), findsOneWidget);
      expect(find.text('Passar p/ J2'), findsOneWidget);
    });

    testWidgets('tapping restart button shows confirmation dialog',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Advance to Turn 2 first
      await tester.tap(find.text('Passar p/ J2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Passar p/ J1'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);

      // Tap restart icon button
      final restartBtn = find.byIcon(Icons.restart_alt);
      expect(restartBtn, findsOneWidget);
      await tester.tap(restartBtn);
      await tester.pumpAndSettle();

      // Verify dialog is shown
      expect(find.text('Reiniciar Partida'), findsOneWidget);
      expect(
        find.text(
          'Deseja reiniciar a partida? Todos os recursos, turnos e bases voltarão ao estado inicial.',
        ),
        findsOneWidget,
      );

      // Tap Cancelar -> Nothing changes
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);

      // Tap restart again and Confirmar
      await tester.tap(restartBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reiniciar'));
      await tester.pumpAndSettle();

      // Verify match state is back to TURNO 1 and J1
      expect(find.text('TURNO 1'), findsOneWidget);
      expect(find.text('J1'), findsOneWidget);
      expect(find.text('Passar p/ J2'), findsOneWidget);
    });
  });

  group('HomeScreen Layout Mode Toggle', () {
    testWidgets(
        'toggles between face-to-face (middle toolbar) and side-by-side (top toolbar)',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Default face-to-face layout: J2 (top, rotated) -> Toolbar -> J1 (bottom)
      final j2CenterBefore = tester.getCenter(find.text('Jogador 2'));
      final toolbarCenterBefore = tester.getCenter(find.text('TURNO 1'));
      final j1CenterBefore = tester.getCenter(find.text('Jogador 1'));

      expect(j2CenterBefore.dy, lessThan(toolbarCenterBefore.dy));
      expect(toolbarCenterBefore.dy, lessThan(j1CenterBefore.dy));

      final rotatedZonesBefore = tester
          .widgetList<RotatablePlayerZone>(find.byType(RotatablePlayerZone))
          .toList();
      expect(rotatedZonesBefore.where((z) => z.isRotated).length, 1);

      // Tap side-by-side layout toggle button
      final toSideBySideBtn = find.byIcon(Icons.view_column_outlined);
      expect(toSideBySideBtn, findsOneWidget);
      await tester.tap(toSideBySideBtn);
      await tester.pumpAndSettle();

      // Side-by-side layout: Toolbar at top, J1 left and J2 right, none rotated
      final toolbarCenterAfter = tester.getCenter(find.text('TURNO 1'));
      final j1CenterAfter = tester.getCenter(find.text('Jogador 1'));
      final j2CenterAfter = tester.getCenter(find.text('Jogador 2'));

      expect(toolbarCenterAfter.dy, lessThan(j1CenterAfter.dy));
      expect(toolbarCenterAfter.dy, lessThan(j2CenterAfter.dy));
      expect(j1CenterAfter.dx, lessThan(j2CenterAfter.dx));

      final rotatedZonesAfter = tester
          .widgetList<RotatablePlayerZone>(find.byType(RotatablePlayerZone))
          .toList();
      expect(rotatedZonesAfter.where((z) => z.isRotated), isEmpty);

      // Tap toggle button again to return to face-to-face
      final toFaceToFaceBtn = find.byIcon(Icons.view_agenda_outlined);
      expect(toFaceToFaceBtn, findsOneWidget);
      await tester.tap(toFaceToFaceBtn);
      await tester.pumpAndSettle();

      expect(
        tester.getCenter(find.text('Jogador 2')).dy,
        lessThan(tester.getCenter(find.text('TURNO 1')).dy),
      );
      expect(
        tester.getCenter(find.text('TURNO 1')).dy,
        lessThan(tester.getCenter(find.text('Jogador 1')).dy),
      );
    });

    testWidgets(
        'side-by-side layout renders without overflow on narrow mobile viewport',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.view_column_outlined));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'side-by-side layout renders without overflow on desktop web viewport',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.view_column_outlined));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
