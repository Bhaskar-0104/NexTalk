import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

// ── Settings State ─────────────────────────────────────────────────────────

class SettingsState {
  final bool notificationSound;
  final bool vibration;
  final bool ledAlert;
  final bool showLastSeen;
  final ThemeMode themeMode;

  const SettingsState({
    this.notificationSound = true,
    this.vibration = true,
    this.ledAlert = true,
    this.showLastSeen = true,
    this.themeMode = ThemeMode.system,
  });

  SettingsState copyWith({
    bool? notificationSound,
    bool? vibration,
    bool? ledAlert,
    bool? showLastSeen,
    ThemeMode? themeMode,
  }) =>
      SettingsState(
        notificationSound: notificationSound ?? this.notificationSound,
        vibration: vibration ?? this.vibration,
        ledAlert: ledAlert ?? this.ledAlert,
        showLastSeen: showLastSeen ?? this.showLastSeen,
        themeMode: themeMode ?? this.themeMode,
      );
}

// ── Settings ViewModel ─────────────────────────────────────────────────────

class SettingsViewModel extends StateNotifier<SettingsState> {
  static const _keySound = 'notif_sound';
  static const _keyVibration = 'notif_vibration';
  static const _keyLed = 'notif_led';
  static const _keyLastSeen = 'show_last_seen';
  static const _keyThemeMode = 'theme_mode';

  SettingsViewModel() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt(_keyThemeMode) ?? ThemeMode.system.index;
    final themeMode = ThemeMode.values.firstWhere((e) => e.index == themeModeIndex, orElse: () => ThemeMode.system);
    
    state = SettingsState(
      notificationSound: prefs.getBool(_keySound) ?? true,
      vibration: prefs.getBool(_keyVibration) ?? true,
      ledAlert: prefs.getBool(_keyLed) ?? true,
      showLastSeen: prefs.getBool(_keyLastSeen) ?? true,
      themeMode: themeMode,
    );
  }

  Future<void> toggleSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, value);
    state = state.copyWith(notificationSound: value);
  }

  Future<void> toggleVibration(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVibration, value);
    state = state.copyWith(vibration: value);
  }

  Future<void> toggleLed(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLed, value);
    state = state.copyWith(ledAlert: value);
  }

  Future<void> toggleLastSeen(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLastSeen, value);
    state = state.copyWith(showLastSeen: value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
    state = state.copyWith(themeMode: mode);
  }
}

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsState>(
        (_) => SettingsViewModel());
