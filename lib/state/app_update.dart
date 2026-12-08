import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/update_checker.dart';

enum AppUpdateStatus { idle, checking, upToDate, available, error }

@immutable
class AppUpdateState {
  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.currentVersion,
    this.latest,
  });

  final AppUpdateStatus status;
  final String? currentVersion;
  final AppReleaseInfo? latest;

  bool get hasUpdate => status == AppUpdateStatus.available && latest != null;

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    String? currentVersion,
    AppReleaseInfo? latest,
    bool clearLatest = false,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      currentVersion: currentVersion ?? this.currentVersion,
      latest: clearLatest ? null : (latest ?? this.latest),
    );
  }
}

class AppUpdateNotifier extends Notifier<AppUpdateState> {
  AppUpdateNotifier({
    UpdateCheckerService? service,
    this.checkInterval = const Duration(hours: 24),
    DateTime Function()? clock,
  }) : _service = service,
       _clock = clock ?? DateTime.now;

  static const _lastCheckedKey = 'zremote.update.lastCheckedMs';
  static const _cachedReleaseKey = 'zremote.update.cachedRelease';

  final UpdateCheckerService? _service;
  final Duration checkInterval;
  final DateTime Function() _clock;

  UpdateCheckerService get _effectiveService =>
      _service ?? UpdateCheckerService.instance;

  bool _inFlight = false;

  @override
  AppUpdateState build() => const AppUpdateState();

  /// Loads current app version without hitting the network.
  Future<String> ensureCurrentVersion() async {
    if (state.currentVersion != null) return state.currentVersion!;
    try {
      final v = await _effectiveService.readCurrentVersion();
      state = state.copyWith(currentVersion: v);
      return v;
    } catch (_) {
      return '';
    }
  }

  /// Background startup check: throttled to once per [checkInterval] and silent on network failures.
  Future<void> checkSilentlyIfNeeded() async {
    if (_inFlight) return;
    _inFlight = true;
    try {
      final current = await _readCurrentVersionSafe();
      if (current == null || current.isEmpty) return;
      state = state.copyWith(currentVersion: current);

      final prefs = await SharedPreferences.getInstance();
      final cached = _readCachedRelease(prefs);
      if (cached != null && compareSemver(cached.version, current) > 0) {
        state = state.copyWith(
          status: AppUpdateStatus.available,
          latest: cached,
        );
      } else if (cached != null) {
        await prefs.remove(_cachedReleaseKey);
      }

      final lastMs = prefs.getInt(_lastCheckedKey);
      if (lastMs != null) {
        final elapsed = _clock().difference(
          DateTime.fromMillisecondsSinceEpoch(lastMs),
        );
        if (elapsed < checkInterval) return;
      }

      final latest = await _effectiveService.fetchLatestRelease();
      await _persistResult(prefs, latest, current);
      if (latest != null && compareSemver(latest.version, current) > 0) {
        state = state.copyWith(
          status: AppUpdateStatus.available,
          latest: latest,
        );
      } else {
        state = state.copyWith(
          status: AppUpdateStatus.upToDate,
          clearLatest: true,
        );
      }
    } catch (_) {
      // Silent startup check: ignore offline/API rate-limit errors.
    } finally {
      _inFlight = false;
    }
  }

  /// Manual check triggered by the user from Settings; surfaces errors clearly.
  Future<AppUpdateState> checkNow() async {
    if (_inFlight) return state;
    _inFlight = true;
    final current = await _readCurrentVersionSafe() ?? state.currentVersion ?? '';
    state = state.copyWith(
      status: AppUpdateStatus.checking,
      currentVersion: current.isEmpty ? null : current,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      final latest = await _effectiveService.fetchLatestRelease();
      await _persistResult(prefs, latest, current);
      if (latest != null &&
          current.isNotEmpty &&
          compareSemver(latest.version, current) > 0) {
        state = state.copyWith(
          status: AppUpdateStatus.available,
          currentVersion: current,
          latest: latest,
        );
      } else {
        state = state.copyWith(
          status: AppUpdateStatus.upToDate,
          currentVersion: current.isEmpty ? null : current,
          clearLatest: true,
        );
      }
    } catch (_) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        currentVersion: current.isEmpty ? null : current,
      );
    } finally {
      _inFlight = false;
    }
    return state;
  }

  Future<String?> _readCurrentVersionSafe() async {
    try {
      final v = await _effectiveService.readCurrentVersion();
      return v.isEmpty ? null : v;
    } catch (_) {
      return null;
    }
  }

  AppReleaseInfo? _readCachedRelease(SharedPreferences prefs) {
    final raw = prefs.getString(_cachedReleaseKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppReleaseInfo.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _persistResult(
    SharedPreferences prefs,
    AppReleaseInfo? latest,
    String current,
  ) async {
    await prefs.setInt(_lastCheckedKey, _clock().millisecondsSinceEpoch);
    if (latest != null &&
        current.isNotEmpty &&
        compareSemver(latest.version, current) > 0) {
      await prefs.setString(_cachedReleaseKey, jsonEncode(latest.toJson()));
    } else {
      await prefs.remove(_cachedReleaseKey);
    }
  }
}

final appUpdateProvider =
    NotifierProvider<AppUpdateNotifier, AppUpdateState>(AppUpdateNotifier.new);
