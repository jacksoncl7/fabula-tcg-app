import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fabula_tcg_app/core/errors/exceptions.dart';
import 'package:fabula_tcg_app/core/theme/fabula_colors.dart';
import 'package:fabula_tcg_app/core/theme/fabula_gradients.dart';
import 'package:fabula_tcg_app/core/theme/fabula_tokens.dart';
import 'package:fabula_tcg_app/core/theme/fabula_typography.dart';
import 'package:fabula_tcg_app/core/theme/widgets/fabula_card.dart';
import 'package:fabula_tcg_app/core/theme/widgets/fabula_gradient_button.dart';
import 'package:fabula_tcg_app/core/utils/player_id.dart';
import 'package:fabula_tcg_app/domain/entities/match_state.dart';
import 'package:fabula_tcg_app/domain/entities/resource_state.dart';
import 'package:fabula_tcg_app/domain/entities/territory_state.dart';
import 'package:fabula_tcg_app/domain/rules/resource_rules.dart';
import 'package:fabula_tcg_app/domain/rules/territory_rules.dart';
import 'package:fabula_tcg_app/presentation/components/counter_button.dart';
import 'package:fabula_tcg_app/presentation/components/rotatable_player_zone.dart';
import 'package:fabula_tcg_app/presentation/components/territory_zone_widget.dart';
import 'package:fabula_tcg_app/presentation/state/ergonomics_provider.dart';
import 'package:fabula_tcg_app/presentation/state/providers.dart';

/// Shows a [SnackBar] on [GameRuleException]s.
void _safeDo(BuildContext context, void Function() action) {
  try {
    action();
  } on GameRuleException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.message),
        backgroundColor: FabulaColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Shared confirmation dialog helper for actions that reset the match state.
Future<bool> _confirmDestructiveMatchAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  Color confirmColor = FabulaColors.error,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: confirmColor),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Confirmation dialog for restarting the match.
Future<void> _showResetConfirmDialog(
    BuildContext context, WidgetRef ref) async {
  final confirmed = await _confirmDestructiveMatchAction(
    context,
    title: 'Reiniciar Partida',
    message:
        'Deseja reiniciar a partida? Todos os recursos, turnos e bases voltarão ao estado inicial.',
    confirmLabel: 'Reiniciar',
  );

  if (confirmed) {
    ref.read(matchProvider.notifier).resetMatch(
          p1Resource: ref.read(player1ResourceProvider.notifier),
          p2Resource: ref.read(player2ResourceProvider.notifier),
          p1Territory: ref.read(player1TerritoryProvider.notifier),
          p2Territory: ref.read(player2TerritoryProvider.notifier),
        );
  }
}

/// Confirmation dialog before switching between 2-player and 1-player mode.
Future<void> _showToggleControlModeConfirmDialog(
  BuildContext context,
  WidgetRef ref, {
  required bool isSinglePlayer,
}) async {
  final confirmed = await _confirmDestructiveMatchAction(
    context,
    title:
        isSinglePlayer ? 'Modo de 2 Jogadores' : 'Modo de Controle Individual',
    message: isSinglePlayer
        ? 'Ao voltar para o modo de 2 jogadores, a partida voltará ao Turno 1 e todos os recursos e bases serão zerados. Deseja continuar?'
        : 'Ao mudar para o modo de 1 jogador, a partida voltará ao Turno 1 e todos os recursos e bases serão zerados. Deseja continuar?',
    confirmLabel: 'Confirmar',
    confirmColor: FabulaColors.blue,
  );

  if (confirmed) {
    ref.read(matchProvider.notifier).toggleControlMode(
          p1Resource: ref.read(player1ResourceProvider.notifier),
          p2Resource: ref.read(player2ResourceProvider.notifier),
          p1Territory: ref.read(player1TerritoryProvider.notifier),
          p2Territory: ref.read(player2TerritoryProvider.notifier),
        );
  }
}

/// Interactive Tabletop Playmat Screen with Brasofuturist styling.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p1 = ref.watch(player1ResourceProvider);
    final p2 = ref.watch(player2ResourceProvider);
    final t1 = ref.watch(player1TerritoryProvider);
    final t2 = ref.watch(player2TerritoryProvider);
    final match = ref.watch(matchProvider);
    final ergonomics = ref.watch(ergonomicsProvider);

    final isP1Active = match.activePlayer == const PlayerId('player_1');
    final isSinglePlayer = match.controlMode == MatchControlMode.singlePlayer;
    final isSideBySide = ergonomics.layoutMode == TableLayoutMode.sideBySide;

    final toolbar = _MatchToolbar(
      turnNumber: match.turnNumber,
      isP1Active: isP1Active,
      isSideBySide: isSideBySide,
      isSinglePlayer: isSinglePlayer,
    );

    final player1Zone = _buildPlayerZone(
      context: context,
      ref: ref,
      title: 'Jogador 1',
      isActive: isSinglePlayer || isP1Active,
      isRotated: false,
      accentColor: FabulaColors.blue,
      resource: p1,
      territory: t1,
      resourceProvider: player1ResourceProvider,
      territoryProvider: player1TerritoryProvider,
      opponentPlayerId: p2.playerId,
      isStreamMode: ergonomics.isStreamModeActive,
    );

    final player2Zone = _buildPlayerZone(
      context: context,
      ref: ref,
      title: 'Jogador 2',
      isActive: !isP1Active,
      isRotated: !isSideBySide,
      accentColor: FabulaColors.red,
      resource: p2,
      territory: t2,
      resourceProvider: player2ResourceProvider,
      territoryProvider: player2TerritoryProvider,
      opponentPlayerId: p1.playerId,
      isStreamMode: ergonomics.isStreamModeActive,
    );

    final Widget bodyContent;
    if (isSinglePlayer) {
      bodyContent = Column(
        children: [
          toolbar,
          Expanded(child: player1Zone),
        ],
      );
    } else if (isSideBySide) {
      bodyContent = Column(
        children: [
          toolbar,
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: player1Zone),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: FabulaColors.border,
                ),
                Expanded(child: player2Zone),
              ],
            ),
          ),
        ],
      );
    } else {
      bodyContent = Column(
        children: [
          Expanded(child: player2Zone),
          toolbar,
          Expanded(child: player1Zone),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: bodyContent),
    );
  }

  Widget _buildPlayerZone({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required bool isActive,
    required bool isRotated,
    required Color accentColor,
    required ResourceState resource,
    required TerritoryState territory,
    required StateNotifierProvider<ResourceNotifier, ResourceState>
        resourceProvider,
    required StateNotifierProvider<TerritoryNotifier, TerritoryState>
        territoryProvider,
    required PlayerId opponentPlayerId,
    required bool isStreamMode,
  }) {
    return RotatablePlayerZone(
      isRotated: isRotated,
      child: _PlayerDashboard(
        title: title,
        isActive: isActive,
        currentResources: resource.currentResources,
        maxResources: resource.maxResources,
        accentColor: accentColor,
        onIncrement: () =>
            ref.read(resourceProvider.notifier).gainBonusResources(1),
        onDecrement: () {
          if (resource.currentResources > 0) {
            ref.read(resourceProvider.notifier).spendResources(1);
          }
        },
        onRestore: () => ref.read(resourceProvider.notifier).restore(),
        isStreamMode: isStreamMode,
        territory: territory,
        onApplyDamage: (baseId, dmg) => _safeDo(
          context,
          () => ref.read(territoryProvider.notifier).applyDamage(baseId, dmg),
        ),
        onConquerBase: (baseId) => _safeDo(
          context,
          () => ref.read(territoryProvider.notifier).conquerBase(
                baseId: baseId,
                newController: opponentPlayerId,
              ),
        ),
      ),
    );
  }
}

class _MatchToolbar extends ConsumerWidget {
  const _MatchToolbar({
    required this.turnNumber,
    required this.isP1Active,
    required this.isSideBySide,
    required this.isSinglePlayer,
  });

  final int turnNumber;
  final bool isP1Active;
  final bool isSideBySide;
  final bool isSinglePlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTopToolbar = isSideBySide || isSinglePlayer;
    final activeAccent =
        (isSinglePlayer || isP1Active) ? FabulaColors.blue : FabulaColors.red;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FabulaTokens.space12,
        vertical: FabulaTokens.space4,
      ),
      decoration: BoxDecoration(
        color: FabulaColors.surfaceOverlay,
        border: isTopToolbar
            ? const Border(
                bottom: BorderSide(color: FabulaColors.border, width: 1),
              )
            : const Border.symmetric(
                horizontal: BorderSide(color: FabulaColors.border, width: 1),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Restart game button
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Reiniciar Partida',
            color: FabulaColors.textSecondary,
            visualDensity: VisualDensity.compact,
            onPressed: () => _showResetConfirmDialog(context, ref),
          ),

          // Turn Counter + Next Turn grouped cleanly to prevent narrow-screen overflow
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FabulaTokens.space12,
                      vertical: FabulaTokens.space4,
                    ),
                    decoration: BoxDecoration(
                      color: FabulaColors.surfaceElevated,
                      borderRadius:
                          BorderRadius.circular(FabulaTokens.radiusSm),
                      border: Border.all(
                        color: activeAccent.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TURNO $turnNumber',
                          style: FabulaTypography.caption.copyWith(
                            fontWeight: FontWeight.w900,
                            color: FabulaColors.textPrimary,
                            letterSpacing: 1.0,
                          ),
                        ),
                        if (!isSinglePlayer) ...[
                          const SizedBox(width: FabulaTokens.space8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: activeAccent,
                            ),
                          ),
                          const SizedBox(width: FabulaTokens.space4),
                          Text(
                            isP1Active ? 'J1' : 'J2',
                            style: FabulaTypography.caption.copyWith(
                              color: activeAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: FabulaTokens.space12),
                  ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ref.read(matchProvider.notifier).advanceTurn(
                            p1Resource:
                                ref.read(player1ResourceProvider.notifier),
                            p2Resource:
                                ref.read(player2ResourceProvider.notifier),
                          );
                    },
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      isSinglePlayer
                          ? 'Próximo Turno'
                          : (isP1Active ? 'Passar p/ J2' : 'Passar p/ J1'),
                      style: FabulaTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: FabulaTokens.space12,
                        vertical: FabulaTokens.space8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(FabulaTokens.radiusSm),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Control mode toggle, Layout toggle & Tabletop Accessibility settings
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  isSinglePlayer ? Icons.group_outlined : Icons.person_outline,
                ),
                tooltip: isSinglePlayer ? 'Modo 2 Jogadores' : 'Modo 1 Jogador',
                color: isSinglePlayer
                    ? FabulaColors.blue
                    : FabulaColors.textSecondary,
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  _showToggleControlModeConfirmDialog(
                    context,
                    ref,
                    isSinglePlayer: isSinglePlayer,
                  );
                },
              ),
              if (!isSinglePlayer)
                IconButton(
                  icon: Icon(
                    isSideBySide
                        ? Icons.view_agenda_outlined
                        : Icons.view_column_outlined,
                  ),
                  tooltip: isSideBySide
                      ? 'Modo Frente a Frente'
                      : 'Modo Lado a Lado',
                  color: isSideBySide
                      ? FabulaColors.blue
                      : FabulaColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    ref.read(ergonomicsProvider.notifier).toggleLayoutMode();
                  },
                ),
              PopupMenuButton<AccessibilityDisplayMode>(
                icon: const Icon(Icons.accessibility_new),
                tooltip: 'Acessibilidade de Mesa',
                padding: EdgeInsets.zero,
                onSelected: (mode) =>
                    ref.read(ergonomicsProvider.notifier).setDisplayMode(mode),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: AccessibilityDisplayMode.standard,
                    child: Text('Padrão'),
                  ),
                  const PopupMenuItem(
                    value: AccessibilityDisplayMode.highContrast,
                    child: Text('Alto Contraste'),
                  ),
                  const PopupMenuItem(
                    value: AccessibilityDisplayMode.grayscale,
                    child: Text('Monocromático'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlayerDashboard extends StatelessWidget {
  const _PlayerDashboard({
    required this.title,
    required this.isActive,
    required this.currentResources,
    required this.maxResources,
    required this.accentColor,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRestore,
    required this.isStreamMode,
    required this.territory,
    required this.onApplyDamage,
    required this.onConquerBase,
  });

  final String title;
  final bool isActive;
  final int currentResources;
  final int maxResources;
  final Color accentColor;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRestore;
  final bool isStreamMode;
  final TerritoryState territory;
  final void Function(String baseId, int damage) onApplyDamage;
  final void Function(String baseId) onConquerBase;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: FabulaTokens.space16,
            vertical: FabulaTokens.space8,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (!isStreamMode)
                Padding(
                  padding: const EdgeInsets.only(bottom: FabulaTokens.space4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: FabulaTypography.phaseLabel.copyWith(
                            color: accentColor,
                            fontWeight:
                                isActive ? FontWeight.w900 : FontWeight.w700,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(width: FabulaTokens.space8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FabulaTokens.space8,
                              vertical: FabulaTokens.space2,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(FabulaTokens.radiusSm),
                              border: Border.all(color: accentColor, width: 1),
                            ),
                            child: Text(
                              'SUA VEZ',
                              style: FabulaTypography.overline.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              // Central Resource Counter (large for table visibility)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: FabulaCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: FabulaTokens.space24,
                    vertical: FabulaTokens.space4,
                  ),
                  borderColor:
                      accentColor.withValues(alpha: isActive ? 0.6 : 0.2),
                  glowColor: isActive ? accentColor : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$currentResources',
                        style: FabulaTypography.displayScore.copyWith(
                          color: FabulaColors.brandGoldenYellow,
                        ),
                      ),
                      Text(
                        ' / $maxResources',
                        style: FabulaTypography.headlineCounter.copyWith(
                          color: FabulaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: FabulaTokens.space8),

              // Resource controls (increment, decrement, restore)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CounterButton(
                      icon: Icons.remove,
                      onPressed: onDecrement,
                      size: FabulaTokens.counterButtonSize,
                      tooltip: 'Gastar 1 Recurso',
                    ),
                    const SizedBox(width: FabulaTokens.space24),
                    FabulaGradientButton(
                      onPressed: onRestore,
                      icon: Icons.refresh,
                      label: 'Restaurar',
                      gradient: FabulaGradients.restoration,
                    ),
                    const SizedBox(width: FabulaTokens.space24),
                    CounterButton(
                      icon: Icons.add,
                      onPressed: onIncrement,
                      size: FabulaTokens.counterButtonSize,
                      tooltip: 'Adicionar Bônus',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: FabulaTokens.space8),

              // Territory zone
              if (!isStreamMode)
                TerritoryZoneWidget(
                  territory: territory,
                  onApplyDamage: onApplyDamage,
                  onConquerBase: onConquerBase,
                  isStreamMode: isStreamMode,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
