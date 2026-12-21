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

  group('HomeScreen Single-Player Control Mode', () {
    testWidgets(
        'shows confirmation dialog before toggling modes and resets to Turn 1 in both directions',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Advance match to TURNO 2 and spend 1 resource from P1
      await tester.tap(find.text('Passar p/ J2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Passar p/ J1'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);

      // Tap single-player toggle button -> opens confirmation dialog
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Modo de Controle Individual'), findsOneWidget);

      // Cancel keeps 2-player mode and TURNO 2
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);
      expect(find.text('Jogador 2'), findsOneWidget);

      // Tap again and Confirm -> switches to single-player, resets to TURNO 1
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('TURNO 1'), findsOneWidget);
      expect(find.text('Jogador 1'), findsOneWidget);
      expect(find.text('Jogador 2'), findsNothing);
      expect(find.text('Próximo Turno'), findsOneWidget);
      expect(find.byIcon(Icons.view_column_outlined), findsNothing);
      expect(find.byIcon(Icons.view_agenda_outlined), findsNothing);

      // Toolbar is at the top above Jogador 1 and Jogador 1 is not rotated
      expect(
        tester.getCenter(find.text('TURNO 1')).dy,
        lessThan(tester.getCenter(find.text('Jogador 1')).dy),
      );
      final zonesInSinglePlayer = tester
          .widgetList<RotatablePlayerZone>(find.byType(RotatablePlayerZone))
          .toList();
      expect(zonesInSinglePlayer.length, 1);
      expect(zonesInSinglePlayer.single.isRotated, isFalse);

      // Advance turn in single-player mode -> goes directly to TURNO 2 (4 / 4)
      await tester.tap(find.text('Próximo Turno'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text(' / 4'), findsOneWidget);

      // Tap button to return to 2-player mode -> opens validation dialog
      await tester.tap(find.byIcon(Icons.group_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Modo de 2 Jogadores'), findsOneWidget);

      // Cancel preserves single-player mode and TURNO 2
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('TURNO 2'), findsOneWidget);
      expect(find.text('Jogador 2'), findsNothing);

      // Confirm returns to 2-player mode, resets to TURNO 1 and 2 / 2 resources
      await tester.tap(find.byIcon(Icons.group_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('TURNO 1'), findsOneWidget);
      expect(find.text('Passar p/ J2'), findsOneWidget);
      expect(find.text('Jogador 1'), findsOneWidget);
      expect(find.text('Jogador 2'), findsOneWidget);
      expect(find.byIcon(Icons.view_column_outlined), findsOneWidget);
    });

    testWidgets(
        'narrow mobile viewport renders without overflow with all toolbar actions',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
