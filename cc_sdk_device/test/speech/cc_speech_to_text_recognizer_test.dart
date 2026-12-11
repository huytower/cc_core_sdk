import 'package:cc_sdk/export_cc_sdk.dart';
import 'package:cc_sdk_device/export_cc_sdk_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Minimal recognizer: initialize succeeds unless [available] is false;
/// listen / stop toggle [isListening].
class _FakeSpeechToText implements SpeechToText {
  _FakeSpeechToText({this.available = true});

  final bool available;
  int initializeCalls = 0;
  int listenCalls = 0;
  int stopCalls = 0;
  int localesCalls = 0;
  String? lastLocaleId;
  Duration? lastPauseFor;
  Duration? lastListenFor;
  bool _listening = false;

  @override
  bool get isListening => _listening;

  /// The plugin drops its listening flag as soon as its own timer fires.
  void markIdle() => _listening = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #initialize:
        initializeCalls++;
        return Future.value(available);
      case #listen:
        listenCalls++;
        lastLocaleId = invocation.namedArguments[#localeId] as String?;
        lastPauseFor = invocation.namedArguments[#pauseFor] as Duration?;
        lastListenFor = invocation.namedArguments[#listenFor] as Duration?;
        _listening = true;
        return Future<void>.value();
      case #stop:
        stopCalls++;
        _listening = false;
        return Future<void>.value();
      case #locales:
        localesCalls++;
        return Future.value([
          LocaleName('vi_VN', 'Vietnamese'),
          LocaleName('en_US', 'English'),
        ]);
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  test('starts one session and passes the locale', () async {
    final fake = _FakeSpeechToText();
    final CcSpeechRecognizer speech = CcSpeechToTextRecognizer(fake);

    final started = await speech.startListening(
      onResult: (_, _) {},
      localeId: 'vi_VN',
    );

    expect(started, isTrue);
    expect(speech.hasListening, isTrue);
    expect(fake.lastLocaleId, 'vi_VN');
  });

  test("uses the caller's timing, else the defaults", () async {
    final timed = _FakeSpeechToText();
    await CcSpeechToTextRecognizer(timed).startListening(
      onResult: (_, _) {},
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 2),
    );
    expect(timed.lastListenFor, const Duration(seconds: 15));
    expect(timed.lastPauseFor, const Duration(seconds: 2));

    final plain = _FakeSpeechToText();
    await CcSpeechToTextRecognizer(plain).startListening(onResult: (_, _) {});
    expect(plain.lastListenFor, CcSpeechToTextRecognizer.defaultListenFor);
    expect(plain.lastPauseFor, CcSpeechToTextRecognizer.defaultPauseFor);
  });

  test('a second start during a session does not listen again', () async {
    final fake = _FakeSpeechToText();
    final speech = CcSpeechToTextRecognizer(fake);

    await speech.startListening(onResult: (_, _) {});
    final again = await speech.startListening(onResult: (_, _) {});

    expect(again, isTrue);
    expect(fake.listenCalls, 1);
  });

  test('initializes only once across sessions', () async {
    final fake = _FakeSpeechToText();
    final speech = CcSpeechToTextRecognizer(fake);

    await speech.startListening(onResult: (_, _) {});
    await speech.stopListening();
    await speech.startListening(onResult: (_, _) {});

    expect(fake.initializeCalls, 1);
    expect(fake.listenCalls, 2);
  });

  test('stopListening stops and fires the session callback once', () async {
    final speech = CcSpeechToTextRecognizer(_FakeSpeechToText());
    var stopped = 0;

    await speech.startListening(
      onResult: (_, _) {},
      onListeningStopped: () => stopped++,
    );
    await speech.stopListening();
    await speech.stopListening();

    expect(speech.hasListening, isFalse);
    expect(stopped, 1);
  });

  test('returns false when the recognizer is unavailable', () async {
    final speech = CcSpeechToTextRecognizer(
      _FakeSpeechToText(available: false),
    );

    expect(await speech.startListening(onResult: (_, _) {}), isFalse);
  });

  test('lists the device locales, none when unavailable', () async {
    expect(await CcSpeechToTextRecognizer(_FakeSpeechToText()).localeIds(), [
      'vi_VN',
      'en_US',
    ]);
    expect(
      await CcSpeechToTextRecognizer(
        _FakeSpeechToText(available: false),
      ).localeIds(),
      isEmpty,
    );
  });

  test('asks the platform for the locales once', () async {
    final fake = _FakeSpeechToText();
    final speech = CcSpeechToTextRecognizer(fake);

    await speech.localeIds();
    await speech.localeIds();

    expect(fake.localesCalls, 1);
  });

  test('stops the platform recognizer even when it reports idle', () async {
    final fake = _FakeSpeechToText();
    final speech = CcSpeechToTextRecognizer(fake);
    var stopped = 0;

    await speech.startListening(
      onResult: (_, _) {},
      onListeningStopped: () => stopped++,
    );
    fake.markIdle();
    await speech.stopListening();

    expect(fake.stopCalls, 1);
    expect(stopped, 1);
  });
}
