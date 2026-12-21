import 'package:cc_sdk/export_cc_sdk.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:injectable/injectable.dart';

/// Sends `{channel, text}` to an injected Firebase callable returning `{ok: true}`.
///
/// The callable SDK attaches available App Check and authentication tokens.
/// Example: `relay.send(channel: 'feedback', text: message)`.
@lazySingleton
class CcFirebaseMessageRelay {
  CcFirebaseMessageRelay(this._callable);

  final HttpsCallable _callable;
  final Map<String, DateTime> _blockedUntil = {};
  final Map<String, int> _failures = {};

  /// Limits the formatted message to the server contract without splitting UTF-16.
  static String _limitText(String text) {
    const maxLength = 3500;
    if (text.length <= maxLength) return text;
    var end = maxLength - 1;
    final last = text.codeUnitAt(end - 1);
    if (last >= 0xD800 && last <= 0xDBFF) end--;
    return '${text.substring(0, end)}…';
  }

  /// Returns false on rejection, malformed acknowledgement or network failure.
  /// Transient failures back off per channel; no message or token is logged.
  Future<bool> send({required String channel, required String text}) async {
    if (text.trim().isEmpty) return false;
    final now = DateTime.now();
    final blockedUntil = _blockedUntil[channel];
    if (blockedUntil != null && now.isBefore(blockedUntil)) return false;
    try {
      final result = await _callable.call<Object?>({
        'channel': channel,
        'text': _limitText(text),
      });
      final data = result.data;
      if (data is! Map || data['ok'] != true) return false;
      _failures.remove(channel);
      _blockedUntil.remove(channel);
      return true;
    } on FirebaseFunctionsException catch (error) {
      if (const {
        'resource-exhausted',
        'unavailable',
        'internal',
        'deadline-exceeded',
      }.contains(error.code)) {
        final failures = (_failures[channel] ?? 0) + 1;
        _failures[channel] = failures;
        final minutes = switch (failures) {
          1 => 15,
          2 => 30,
          _ => 60,
        };
        _blockedUntil[channel] = now.add(Duration(minutes: minutes));
      }
      'Message relay rejected: ${error.code}'.Log('CcFirebaseMessageRelay');
      return false;
    } catch (_) {
      'Message relay failed'.Log('CcFirebaseMessageRelay');
      return false;
    }
  }
}
