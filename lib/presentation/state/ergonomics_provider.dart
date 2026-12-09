import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Accessibility visual mode configuration.
enum AccessibilityDisplayMode {
  standard,
  highContrast,
  grayscale,
}

/// Tabletop field layout orientation.
enum TableLayoutMode {
  faceToFace,
  sideBySide,
}

/// State for ergonomic and accessibility settings during a match.
@immutable
class ErgonomicsState {
  const ErgonomicsState({
    this.themeMode = ThemeMode.dark,
    this.displayMode = AccessibilityDisplayMode.standard,
    this.layoutMode = TableLayoutMode.faceToFace,
    this.isStreamModeActive = false,
    this.isWakelockEnabled = true,
  });

  final ThemeMode themeMode;
  final AccessibilityDisplayMode displayMode;
  final TableLayoutMode layoutMode;
  final bool isStreamModeActive;
  final bool isWakelockEnabled;

  ErgonomicsState copyWith({
    ThemeMode? themeMode,
    AccessibilityDisplayMode? displayMode,
    TableLayoutMode? layoutMode,
    bool? isStreamModeActive,
    bool? isWakelockEnabled,
  }) {
    return ErgonomicsState(
      themeMode: themeMode ?? this.themeMode,
      displayMode: displayMode ?? this.displayMode,
      layoutMode: layoutMode ?? this.layoutMode,
      isStreamModeActive: isStreamModeActive ?? this.isStreamModeActive,
      isWakelockEnabled: isWakelockEnabled ?? this.isWakelockEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ErgonomicsState &&
        other.themeMode == themeMode &&
        other.displayMode == displayMode &&
        other.layoutMode == layoutMode &&
        other.isStreamModeActive == isStreamModeActive &&
        other.isWakelockEnabled == isWakelockEnabled;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        displayMode,
        layoutMode,
        isStreamModeActive,
        isWakelockEnabled,
      );
}

/// Notifier to control themes, stream overlays, and table display options.
class ErgonomicsNotifier extends StateNotifier<ErgonomicsState> {
  ErgonomicsNotifier() : super(const ErgonomicsState());

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setDisplayMode(AccessibilityDisplayMode mode) {
    state = state.copyWith(displayMode: mode);
  }

  void setLayoutMode(TableLayoutMode mode) {
    state = state.copyWith(layoutMode: mode);
  }

  void toggleLayoutMode() {
    final next = state.layoutMode == TableLayoutMode.faceToFace
        ? TableLayoutMode.sideBySide
        : TableLayoutMode.faceToFace;
    state = state.copyWith(layoutMode: next);
  }

  void toggleStreamMode() {
    state = state.copyWith(isStreamModeActive: !state.isStreamModeActive);
  }

  void setWakelock(bool enabled) {
    state = state.copyWith(isWakelockEnabled: enabled);
  }
}

/// Global ergonomics and accessibility provider.
final ergonomicsProvider =
    StateNotifierProvider<ErgonomicsNotifier, ErgonomicsState>((ref) {
  return ErgonomicsNotifier();
});
