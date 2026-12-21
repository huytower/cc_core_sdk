import 'package:catcher_2/model/platform_type.dart';
import 'package:catcher_2/model/report.dart';
import 'package:cc_sdk/export_cc_sdk.dart';
import 'package:cc_sdk_slack/export_cc_sdk_slack.dart';
import 'package:cc_sdk_slack/src/cc_slack_alert_support.dart';
import 'package:flutter_test/flutter_test.dart';

class _Relay {
  final messages = <String>[];
  bool hasAccepted = true;

  Future<bool> send(String text) async {
    messages.add(text);
    return hasAccepted;
  }
}

class _Attestation extends CcNoopAppAttestation {
  const _Attestation();

  @override
  Future<String> statusDescription() async => 'Verified';
}

Report _report(String error) => Report(
  StateError(error),
  StackTrace.fromString('#0 CartPage.build (package:shop/cart_page.dart:10:5)'),
  DateTime(2026, 1, 2, 15, 4),
  {'brand': 'Pixel', 'model': '8', 'version.release': '15'},
  {'version': '2.0.0', 'buildNumber': '42'},
  {},
  null,
  PlatformType.android,
  null,
);

void main() {
  late _Relay relay;
  setUp(() {
    relay = _Relay();
    CcSlackAlertSupport.resetThrottle();
  });

  test('feedback relays translated content and deduplicates success', () async {
    final reporter = CcSlackFeedbackReporter(sendMessage: relay.send);
    const feedback = CcFeedback(text: 'Great', rating: 5);
    expect(await reporter.send(feedback), isTrue);
    expect(await reporter.send(feedback), isFalse);
    expect(relay.messages, [
      CcSlackFeedbackReporter.format(feedback, CcFeedbackLabels.english),
    ]);
  });

  test('feedback can retry immediately after a rejected delivery', () async {
    relay.hasAccepted = false;
    final reporter = CcSlackFeedbackReporter(sendMessage: relay.send);
    const feedback = CcFeedback(text: 'Please help');
    expect(await reporter.send(feedback), isFalse);
    relay.hasAccepted = true;
    expect(await reporter.send(feedback), isTrue);
    expect(relay.messages, hasLength(2));
  });

  test('feedback contains sender failures and allows retry', () async {
    var attempts = 0;
    final reporter = CcSlackFeedbackReporter(
      sendMessage: (_) async {
        if (++attempts == 1) throw StateError('offline');
        return true;
      },
    );
    expect(await reporter.send(const CcFeedback(text: 'Help')), isFalse);
    expect(await reporter.send(const CcFeedback(text: 'Help')), isTrue);
  });

  test('crash filter stays local, other errors reach the relay', () async {
    final reporter = CcSlackCrashReporter(
      sendMessage: relay.send,
      ignoredErrors: const ['expected retry'],
      attestation: const _Attestation(),
    );
    await reporter.recordError(
      Exception('expected retry'),
      null,
      reason: 'test',
    );
    expect(relay.messages, isEmpty);
    await reporter.recordError(Exception('unexpected'), null, reason: 'test');
    await reporter.recordError(Exception('unexpected'), null, reason: 'test');
    expect(relay.messages, hasLength(1));
    expect(relay.messages.single, contains('unexpected'));
  });

  test('a rejected crash is not marked as sent', () async {
    relay.hasAccepted = false;
    final reporter = CcSlackCrashReporter(sendMessage: relay.send);
    await reporter.recordError(Exception('retry'), null, reason: 'test');
    relay.hasAccepted = true;
    await reporter.recordError(Exception('retry'), null, reason: 'test');
    expect(relay.messages, hasLength(2));
  });

  test('crash reporting never throws a relay failure', () async {
    final reporter = CcSlackCrashReporter(
      sendMessage: (_) async {
        throw StateError('offline');
      },
    );
    await expectLater(
      reporter.recordError(Exception('original'), null, reason: 'test'),
      completes,
    );
  });

  test('Catcher handler relays the existing structured report', () async {
    final handler = CcSlackHandler(
      sendMessage: relay.send,
      attestation: const _Attestation(),
    );
    expect(await handler.handle(_report('cart empty'), null), isTrue);
    expect(await handler.handle(_report('cart empty'), null), isTrue);
    expect(relay.messages, hasLength(1));
    final message = relay.messages.single;
    expect(message, contains('Bad state: cart empty'));
    expect(message, contains('package:shop/cart_page.dart:10:5'));
    expect(message, contains('2.0.0 (42)'));
    expect(message, contains('Pixel 8'));
    expect(message, contains('Verified'));
  });

  test('Catcher handler returns false when the relay fails', () async {
    final handler = CcSlackHandler(
      sendMessage: (_) async {
        throw StateError('offline');
      },
    );
    expect(await handler.handle(_report('failed delivery'), null), isFalse);
  });
}
