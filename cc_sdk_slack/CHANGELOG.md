# Changelog

## Unreleased

### Breaking (next release: 3.0.0)

- Removed direct Incoming Webhook delivery and the `webhookUrl` argument from
  all reporters/handlers. Migration: inject `sendMessage` backed by an
  authenticated server relay; keep Slack credentials on that server.

- Methods that answer yes/no use the `has` prefix too: `isIgnored` -> `hasIgnored`, `isThrottled` -> `hasThrottled`.
  Migration: rename the calls.
- Booleans use the `has` prefix instead of `is` (root `AGENTS.md`
  rule 12): `hasConfigured`. Migration: rename the references (same behaviour).

### Other

- `CcSlackCrashReporter` takes `ignoredErrors` (a list of strings or `RegExp`s):
  an error whose text matches is not posted to Slack, while other reporters in
  a `CcCompositeCrashReporter` still receive it. For expected, transient noise
  such as a service rate limit.
- Fixed the alert time: it mixed a 24-hour hour with AM/PM (`22:19 PM`); it
  is now a 12-hour clock (`10:19 PM`). Catcher2 alerts (`CcSlackHandler`)
  show the device's real UTC offset instead of a fixed `(GMT+7)`.
- Added `CcSlackCrashReporter`, a `CcCrashReporter` that posts each recorded
  error (caught or uncaught) to a Slack webhook, with app version, device and
  App Check state. It shares a 5-minute duplicate throttle with
  `CcSlackHandler`, so an error reaching both is posted once.
- Added `example/main.dart` and tests; `test/example_test.dart` keeps the example working.

## 2.0.0

- First release, split out of `cc_sdk` so that apps which do not use this
  capability do not pull its dependencies. Provides `CcSlackHandler` (crash alerts) and `CcSlackFeedbackReporter` (as `CcFeedbackReporter`).
