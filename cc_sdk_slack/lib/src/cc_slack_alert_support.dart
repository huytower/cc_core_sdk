import 'dart:convert';
import 'dart:io';

import 'package:cc_sdk/export_cc_sdk.dart';
import 'package:crypto/crypto.dart';

/// Pieces shared by the Slack error alerts (`CcSlackHandler` for Catcher2
/// reports, `CcSlackCrashReporter` for `CcCrashReporter` calls). Internal.
class CcSlackAlertSupport {
  CcSlackAlertSupport._();

  /// Identical alerts within this window are sent once.
  static const Duration throttleWindow = Duration(minutes: 15);

  /// Maximum Slack crash alerts per device per calendar day.
  static const int dailyQuota = 10;

  /// Last send time per alert key, shared by every Slack alert so the same
  /// error reaching both paths is posted once.
  static final Map<String, DateTime> _lastSent = {};
  static String _quotaDate = '';
  static int _dailyCount = 0;
  static Future<void>? _loading;

  static final RegExp _emailPattern = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _secretParamPattern = RegExp(
    r'(token|key|secret|password|apikey|api_key)\s*[:=]\s*\S+',
    caseSensitive: false,
  );
  static final RegExp _queryPattern = RegExp(r'(https?://[^\s?]+)\?[^\s]+');

  /// Loads persisted throttle/quota state once (best-effort, never throws).
  static Future<void> ensureLoaded({File? stateFile}) =>
      _loading ??= _load(stateFile);

  static Future<void> _load(File? stateFile) async {
    try {
      final file = stateFile ?? await _stateFile();
      if (!file.existsSync()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return;
      _quotaDate = decoded['date'] as String? ?? '';
      _dailyCount = (decoded['count'] as num?)?.toInt() ?? 0;
      final legacy = decoded['version'] != 2;
      final keys = decoded['keys'];
      if (keys is Map) {
        for (final entry in keys.entries) {
          final ms = (entry.value as num?)?.toInt();
          if (ms != null) {
            _lastSent[legacy
                ? throttleKey(entry.key.toString())
                : entry.key.toString()] = DateTime.fromMillisecondsSinceEpoch(
              ms,
            );
          }
        }
      }
      if (legacy) await _persistBestEffort(DateTime.now(), stateFile: file);
    } catch (_) {
      // Ignore persistence errors (e.g. unit tests without path_provider).
    }
  }

  /// Redacts emails, tokens, URL query strings, and caps length.
  static String sanitize(String input, {int maxLength = 200}) {
    var out = input
        .replaceAll(_emailPattern, '[redacted-email]')
        .replaceAll(_bearerPattern, 'Bearer [redacted]')
        .replaceAllMapped(
          _secretParamPattern,
          (m) => '${m.group(1)}=[redacted]',
        )
        .replaceAllMapped(_queryPattern, (m) => '${m.group(1)}?[redacted]')
        .trim();
    if (out.length > maxLength) {
      out = '${out.substring(0, maxLength - 1)}…';
    }
    return out;
  }

  static String throttleKey(Object? error) =>
      sha256.convert(utf8.encode(headline(error))).toString();

  /// The first line of [error]: the alert's title and throttle key.
  static String headline(Object? error) =>
      (error?.toString() ?? 'Unknown Error').split('\n').first.trim();

  /// Whether [error] matches one of [ignored]: a [String] is a substring of
  /// the error text, a [RegExp] is searched in it. Used to keep known,
  /// expected noise (e.g. a service rate limit) out of the channel.
  static bool hasIgnored(Object? error, List<Pattern> ignored) {
    if (ignored.isEmpty) return false;
    final text = error?.toString() ?? '';
    return ignored.any((pattern) => text.contains(pattern));
  }

  /// Whether [key] was sent less than [throttleWindow] ago or daily quota is hit.
  static bool hasThrottled(String key, {DateTime? now}) {
    final current = now ?? DateTime.now();
    if (hasExceededDailyQuota(now: current)) return true;
    final last = _lastSent[key];
    if (last == null) return false;
    return current.difference(last) < throttleWindow;
  }

  static bool hasExceededDailyQuota({DateTime? now}) {
    final today = _dayKey(now ?? DateTime.now());
    if (_quotaDate != today) return false;
    return _dailyCount >= dailyQuota;
  }

  /// Records that [key] was sent and persists state best-effort.
  static Future<void> markSent(
    String key, {
    DateTime? now,
    File? stateFile,
  }) async {
    final current = now ?? DateTime.now();
    final today = _dayKey(current);
    if (_quotaDate != today) {
      _quotaDate = today;
      _dailyCount = 0;
    }
    _dailyCount++;
    _lastSent[key] = current;
    await _persistBestEffort(current, stateFile: stateFile);
  }

  /// Clears the throttle and quota; for tests.
  static void resetThrottle() {
    _lastSent.clear();
    _quotaDate = '';
    _dailyCount = 0;
    _loading = null;
  }

  static String _dayKey(DateTime t) {
    final local = t.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  static Future<File> _stateFile() async {
    final logFile = await CcCrashLogPaths.resolveLogFile();
    return File(
      '${logFile.parent.path}${Platform.pathSeparator}cc_slack_alert_state.json',
    );
  }

  static Future<void> _persistBestEffort(
    DateTime now, {
    File? stateFile,
  }) async {
    try {
      final file = stateFile ?? await _stateFile();
      final cutoff = now.subtract(throttleWindow);
      final activeKeys = <String, int>{
        for (final e in _lastSent.entries)
          if (e.value.isAfter(cutoff)) e.key: e.value.millisecondsSinceEpoch,
      };
      await file.writeAsString(
        jsonEncode({
          'version': 2,
          'date': _quotaDate,
          'count': _dailyCount,
          'keys': activeKeys,
        }),
      );
    } catch (_) {}
  }

  /// The first app frame of [stackTrace] (`package:` path and member),
  /// skipping Flutter, Catcher2 and Dart's async machinery.
  static String whereFromStack(String stackTrace) {
    for (final line in stackTrace.split('\n')) {
      final trimmed = line.trim();
      if (!trimmed.contains('package:') ||
          trimmed.contains('package:flutter/') ||
          trimmed.contains('package:catcher_2/')) {
        continue;
      }
      final match = RegExp(
        r'#\d+\s+(.*?)\s+\((package:.*?)\)',
      ).firstMatch(trimmed);
      return match != null ? '${match.group(2)} [${match.group(1)}]' : trimmed;
    }
    return 'Unknown location';
  }

  /// `yyyy-MM-dd hh:mm AM` in local time, on a 12-hour clock
  /// (22:19 → `10:19 PM`, 00:05 → `12:05 AM`, 12:30 → `12:30 PM`).
  static String localTimestamp(DateTime time) {
    final local = time.toLocal();
    String two(int n) => n >= 10 ? '$n' : '0$n';
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(hour12)}:${two(local.minute)} $amPm';
  }

  /// The device's UTC offset at [time], e.g. `GMT+7`, `GMT-5`, `GMT+5:30`.
  static String gmtOffset(DateTime time) {
    final offset = time.toLocal().timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    final rest = minutes % 60;
    return 'GMT$sign${minutes ~/ 60}${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
  }
}
