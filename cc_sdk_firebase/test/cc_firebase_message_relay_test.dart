import 'package:cc_sdk_firebase/export_cc_sdk_firebase.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

class _Result<T> implements HttpsCallableResult<T> {
  _Result(this.data);
  @override
  final T data;
}

class _Callable implements HttpsCallable {
  final requests = <Object?>[];
  Object? response = {'ok': true};
  Object? error;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    requests.add(parameters);
    final failure = error;
    if (failure != null) throw failure;
    return _Result<T>(response as T);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('uses callable data contract and requires acknowledgement', () async {
    final callable = _Callable();
    final relay = CcFirebaseMessageRelay(callable);
    expect(await relay.send(channel: 'feedback', text: 'Hello'), isTrue);
    expect(callable.requests.single, {'channel': 'feedback', 'text': 'Hello'});
    for (final value in [
      null,
      'ok',
      {'ok': false},
      {'ok': 'true'},
    ]) {
      callable.response = value;
      expect(await relay.send(channel: 'feedback', text: 'Hello'), isFalse);
    }
  });

  test('does not call the backend for blank text', () async {
    final callable = _Callable();
    expect(
      await CcFirebaseMessageRelay(
        callable,
      ).send(channel: 'feedback', text: '  '),
      isFalse,
    );
    expect(callable.requests, isEmpty);
  });

  test(
    'caps long feedback without breaking an emoji at the boundary',
    () async {
      final callable = _Callable();
      final text = '${'a' * 3498}😀more';
      expect(
        await CcFirebaseMessageRelay(
          callable,
        ).send(channel: 'feedback', text: text),
        isTrue,
      );
      final sent = (callable.requests.single as Map)['text'] as String;
      expect(sent.length, lessThanOrEqualTo(3500));
      expect(sent.endsWith('…'), isTrue);
      expect(sent.runes, isNot(contains(0xFFFD)));
      expect(sent.codeUnitAt(sent.length - 2), 0x61);
    },
  );

  test(
    'App Check/auth rejection fails closed and permits a later retry',
    () async {
      final callable = _Callable()
        ..error = FirebaseFunctionsException(
          code: 'unauthenticated',
          message: '',
        );
      final relay = CcFirebaseMessageRelay(callable);
      expect(await relay.send(channel: 'feedback', text: 'Hi'), isFalse);
      callable.error = null;
      expect(await relay.send(channel: 'feedback', text: 'Hi'), isTrue);
      expect(callable.requests, hasLength(2));
    },
  );

  for (final code in [
    'resource-exhausted',
    'unavailable',
    'internal',
    'deadline-exceeded',
  ]) {
    test('$code backs off only the affected channel', () async {
      final callable = _Callable()
        ..error = FirebaseFunctionsException(code: code, message: '');
      final relay = CcFirebaseMessageRelay(callable);
      expect(await relay.send(channel: 'crash', text: 'error'), isFalse);
      callable.error = null;
      expect(await relay.send(channel: 'crash', text: 'error'), isFalse);
      expect(await relay.send(channel: 'feedback', text: 'Hi'), isTrue);
      expect(callable.requests, hasLength(2));
    });
  }

  test('contains unexpected transport exceptions', () async {
    final callable = _Callable()..error = StateError('offline');
    expect(
      await CcFirebaseMessageRelay(
        callable,
      ).send(channel: 'crash', text: 'error'),
      isFalse,
    );
  });
}
