import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fabula_tcg_app/core/utils/player_id.dart';
import 'package:fabula_tcg_app/domain/entities/match_state.dart';
import 'package:fabula_tcg_app/domain/rules/resource_rules.dart';
import 'package:fabula_tcg_app/domain/rules/territory_rules.dart';

/// Manages the match round, control mode, and turn progression.
///
/// Rules implemented:
/// - Match starts at Turn 1 with Player 1 active.
/// - In two-player mode, passing turn alternates between Player 1 and Player 2:
///   - If Player 1 was active, active player becomes Player 2.
///     If Player 2 has not had their first active turn yet, Player 2 plays turn 1 (or restores).
///     If Player 2 already played turn 1, Player 2 advances to next turn (+2 max).
///   - If Player 2 was active, match turn advances (+1), active player becomes Player 1,
///     and Player 1 advances to next turn (+2 max, restored).
/// - In single-player mode, passing turn advances Player 1 directly to the next turn (+2 max, restored).
/// - Unspent resources from the inactive player remain available for Maneuvers (Rule 1.7.3).
/// - Reset restores all resources, territories, and match state back to Turn 1 with Player 1 active.
class MatchNotifier extends StateNotifier<MatchState> {
  MatchNotifier({
    PlayerId initialActivePlayer = const PlayerId('player_1'),
    MatchControlMode initialControlMode = MatchControlMode.twoPlayers,
  }) : super(
          MatchState(
            turnNumber: 1,
            activePlayer: initialActivePlayer,
            controlMode: initialControlMode,
          ),
        );

  /// Advances the match to the next turn.
  ///
  /// In [MatchControlMode.singlePlayer], increments [MatchState.turnNumber]
  /// and advances Player 1's resources directly (+2 max, restored).
  ///
  /// In [MatchControlMode.twoPlayers], applies alternating turn progression:
  /// - Passing from Player 1 to Player 2:
  ///   - If Turn 1 and P2 hasn't taken their active turn yet: P2 plays their Turn 1 (keeps/restores initial resources).
  ///   - Otherwise: P2 advances to their next active turn (+2 max resources, restored).
  /// - Passing from Player 2 to Player 1:
  ///   - Match turnNumber increments by 1.
  ///   - P1 advances to their next active turn (+2 max resources, restored).
  void advanceTurn({
    required ResourceNotifier p1Resource,
    required ResourceNotifier p2Resource,
  }) {
    if (state.controlMode == MatchControlMode.singlePlayer) {
      final nextMatchTurn = state.turnNumber + 1;
      p1Resource.advanceToNextTurn();
      state = state.copyWith(
        turnNumber: nextMatchTurn,
        activePlayer: const PlayerId('player_1'),
      );
      return;
    }

    if (state.activePlayer == const PlayerId('player_1')) {
      final isP2FirstTurn =
          p2Resource.state.turnNumber == 1 && state.turnNumber == 1;
      if (!isP2FirstTurn) {
        p2Resource.advanceToNextTurn();
      } else {
        p2Resource.restore();
      }
      state = state.copyWith(activePlayer: const PlayerId('player_2'));
    } else {
      final nextMatchTurn = state.turnNumber + 1;
      p1Resource.advanceToNextTurn();
      state = state.copyWith(
        turnNumber: nextMatchTurn,
        activePlayer: const PlayerId('player_1'),
      );
    }
  }

  /// Resets the full match (resources, territories, and match turn) to initial state.
  ///
  /// Preserves the current [MatchState.controlMode] unless [controlMode] is provided.
  void resetMatch({
    required ResourceNotifier p1Resource,
    required ResourceNotifier p2Resource,
    required TerritoryNotifier p1Territory,
    required TerritoryNotifier p2Territory,
    MatchControlMode? controlMode,
  }) {
    p1Resource.reset();
    p2Resource.reset();
    p1Territory.resetTerritory();
    p2Territory.resetTerritory();
    state = MatchState(
      turnNumber: 1,
      activePlayer: const PlayerId('player_1'),
      controlMode: controlMode ?? state.controlMode,
    );
  }

  /// Toggles between 2-player and 1-player control mode, resetting the full match to Turn 1.
  void toggleControlMode({
    required ResourceNotifier p1Resource,
    required ResourceNotifier p2Resource,
    required TerritoryNotifier p1Territory,
    required TerritoryNotifier p2Territory,
  }) {
    final nextMode = state.controlMode == MatchControlMode.twoPlayers
        ? MatchControlMode.singlePlayer
        : MatchControlMode.twoPlayers;
    resetMatch(
      p1Resource: p1Resource,
      p2Resource: p2Resource,
      p1Territory: p1Territory,
      p2Territory: p2Territory,
      controlMode: nextMode,
    );
  }
}
