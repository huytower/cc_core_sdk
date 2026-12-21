import 'package:cc_sdk/export_cc_sdk.dart';

/// [CcFeedbackReporter] that sends formatted feedback through a server relay.
///
/// An identical message sent again within [duplicateWindow] (a double tap)
/// is dropped. Never throws.
class CcSlackFeedbackReporter implements CcFeedbackReporter {
  CcSlackFeedbackReporter({
    required Future<bool> Function(String text) sendMessage,
  }) : _sendMessage = sendMessage;

  final Future<bool> Function(String text) _sendMessage;
  String? _lastMessage;
  DateTime? _lastSentAt;

  static const String _tag = 'CcSlackFeedbackReporter';
  static const Duration duplicateWindow = Duration(seconds: 3);

  @override
  Future<bool> send(
    CcFeedback feedback, {
    CcFeedbackLabels labels = CcFeedbackLabels.english,
  }) async {
    final message = format(feedback, labels);
    final now = DateTime.now();
    if (_lastMessage == message &&
        _lastSentAt != null &&
        now.difference(_lastSentAt!) < duplicateWindow) {
      '⚠️ Dropped duplicate feedback within ${duplicateWindow.inSeconds}s'.Log(
        _tag,
      );
      return false;
    }
    // Reserve the message before awaiting so concurrent taps are deduplicated.
    _lastMessage = message;
    _lastSentAt = now;
    try {
      final hasSent = await _sendMessage(message);
      if (!hasSent && _lastMessage == message) {
        _lastMessage = null;
        _lastSentAt = null;
      }
      return hasSent;
    } catch (_) {
      if (_lastMessage == message) {
        _lastMessage = null;
        _lastSentAt = null;
      }
      'Feedback relay failed'.Log(_tag);
      return false;
    }
  }

  /// The Slack message (mrkdwn) for [feedback].
  static String format(CcFeedback feedback, CcFeedbackLabels labels) {
    String list(List<String> items) =>
        items.isEmpty ? labels.none : items.join(', ');
    final rating = feedback.rating;
    final text = feedback.text.trim();
    return '*${labels.title}*\n'
        '*${labels.rating}:* '
        '${rating == null ? labels.notRated : '⭐ ${rating.toStringAsFixed(1)}/5'}\n'
        '*${labels.praise}:* ${list(feedback.praise)}\n'
        '*${labels.criticism}:* ${list(feedback.criticism)}\n'
        '*${labels.text}:* ${text.isEmpty ? labels.noText : text}';
  }
}
