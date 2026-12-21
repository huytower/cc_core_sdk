# cc_sdk_slack

Slack message formatting and reporting through an injected server relay.
The package contains no direct webhook HTTP transport and accepts no Slack URL.

| Capability | Class |
|---|---|
| Caught/uncaught errors | `CcSlackCrashReporter` as `CcCrashReporter` |
| Catcher2 reports | `CcSlackHandler` as `ReportHandler` |
| User feedback | `CcSlackFeedbackReporter` as `CcFeedbackReporter` |

Inject `Future<bool> Function(String text) sendMessage` into each reporter.
The sender must authenticate to your backend and return true only after its
acknowledgement. For Firebase, use `CcFirebaseMessageRelay` from
`cc_sdk_firebase`; the app selects the callable, region and channel.

```dart
CcSlackFeedbackReporter(
  sendMessage: (text) => relay.send(channel: 'feedback', text: text),
);
```

The server owns Slack credentials, input validation and enforcement.
The local duplicate throttle and crash quota only reduce accidental traffic.
Feedback captions still come from the app as translated `CcFeedbackLabels`.
The example is an offline UI demonstration using `CcNoopFeedbackReporter`.
