/// Slack message formatting and reporting through an injected server relay.
///
/// The app constructs reporters with an authenticated sendMessage callback:
/// `CcSlackHandler` for Catcher2 crash alerts, `CcSlackCrashReporter` as a
/// `CcCrashReporter` (caught and uncaught errors), `CcSlackFeedbackReporter` as
/// the `CcFeedbackReporter`.
library;

export 'package:cc_sdk_slack/src/cc_slack_crash_reporter.dart';
export 'package:cc_sdk_slack/src/cc_slack_feedback_reporter.dart';
export 'package:cc_sdk_slack/src/cc_slack_handler.dart';
