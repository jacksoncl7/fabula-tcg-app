import 'package:fabula_tcg_app/core/utils/player_id.dart';

/// Controls whether the app tracks two players or a single player.
enum MatchControlMode {
  twoPlayers,
  singlePlayer,
}

/// Immutable state representing the active match turn and current active player.
class MatchState {
  const MatchState({
    required this.turnNumber,
    required this.activePlayer,
    this.controlMode = MatchControlMode.twoPlayers,
  }) : assert(turnNumber >= 1, 'Turn number must be at least 1');

  /// Current match round / turn number (starts at 1).
  final int turnNumber;

  /// Player currently taking their active turn.
  final PlayerId activePlayer;

  /// Active player control mode (2 players vs individual 1 player).
  final MatchControlMode controlMode;

  MatchState copyWith({
    int? turnNumber,
    PlayerId? activePlayer,
    MatchControlMode? controlMode,
  }) {
    return MatchState(
      turnNumber: turnNumber ?? this.turnNumber,
      activePlayer: activePlayer ?? this.activePlayer,
      controlMode: controlMode ?? this.controlMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchState &&
          runtimeType == other.runtimeType &&
          turnNumber == other.turnNumber &&
          activePlayer == other.activePlayer &&
          controlMode == other.controlMode;

  @override
  int get hashCode => Object.hash(turnNumber, activePlayer, controlMode);

  @override
  String toString() =>
      'MatchState(turnNumber: $turnNumber, activePlayer: $activePlayer, controlMode: $controlMode)';
}
