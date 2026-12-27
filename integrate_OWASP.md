# OWASP Mobile Security Integration Guide (Reusable)

This guide describes reusable Android/iOS controls in the SDK and the contracts
a consuming application must supply. It is a scoped integration checklist, not
a claim of complete OWASP MASVS coverage or release certification.

## Source and evidence boundary

Reviewed on 27 December 2026 against SDK revision `0130690f`. Current source
takes precedence over older implementation notes. An SDK control does not prove
the consuming app's build flags, backend enforcement, OS behavior or production
configuration. App-specific migration models and business policy belong to the
application, outside the SDK.

## Controls and ownership

| Item | Relevant risk | Current reusable behavior / application responsibility | Verification boundary |
|---|---|---|---|
| 1 — Transport | M5 Insecure Communication; M8 Security Misconfiguration; MASVS-NETWORK-1 | The app owns endpoint policy, Dio interceptors and native transport configuration. Preserve normal certificate validation. The SDK does not establish a universal HTTPS policy for every client. | Test each transport and the effective release configuration. A configurable app interceptor is not proof of all network traffic. |
| 2 — WebView | M4 Insufficient Input/Output Validation; M8; MASVS-PLATFORM-2 | The companion micro-feature package provides remote navigation policy and a separate bundled-document policy. Callers supply approved URLs/assets and language scripts. The SDK core owns neither app URLs nor legal content. | Navigation delegates do not control every HTML subresource. Verify native redirects, links, back navigation and required content. |
| 3 — Diagnostic relay | M1 Improper Credential Usage; M6 Inadequate Privacy Controls | `CcSlackCrashReporter`, `CcSlackFeedbackReporter` and `CcSlackHandler` receive an injected `sendMessage` callback. Direct webhook transport is removed. The optional Firebase capability's `CcFirebaseMessageRelay` sends channel/text to an injected callable, limits text and accepts only `{ok: true}`; transient failures back off per channel. | The app owns callable name/region/timeout and the server owns credentials. Server authentication, App Check enforcement, schema, quotas, redaction and delivery guarantees must be assessed separately. Available client tokens do not prove server authorization. |
| 4 — Permissions | M6; M8; MASVS-PRIVACY-1 | The consuming app declares only permissions required by its enabled capabilities and requests them at the point of use. | Inspect merged Android/iOS artifacts and test allow/deny/revoke flows. |
| 5 — Backup | M9 Insecure Data Storage; M6; MASVS-STORAGE-2 | The consuming app classifies device-bound stores, keys, session caches and diagnostics, then supplies Android legacy/modern and iOS backup policy. | Verify actual paths, newly created files, restore and device transfer. Exclusions can remove recovery of local-only data; document that product policy explicitly. |
| 6 — Local storage | M9; MASVS-STORAGE-1; MASVS-CRYPTO-2 | The app owns encryption configuration, OS-backed key lifecycle and any migration. Use supported libraries; preserve authoritative records and fail closed on unreadable state. No app-specific ledger migration API is supplied by this SDK. | Test complete persisted records, interruption recovery and missing/unavailable keys. Native key/file behavior and startup performance require device evidence. |
| 7 — Server authorization | M3 Insecure Authentication/Authorization; MASVS-AUTH-1 | The backend owns identity, ownership, entitlement and business-invariant enforcement. Local feature flags and client attestation checks do not grant server permission. | Verify the actual backend source, compatible client protocol, positive/negative tests and deployed configuration for each app. |
| 8a — Supply chain | M2 Inadequate Supply Chain Security; MASVS-CODE-3 | Consuming repositories own lockfiles, pinned Actions, dependency review and vulnerability checks. | Pinning inputs alone does not establish reproducible artifacts or absence of vulnerabilities. Record clean-checkout CI and dependency inventory results. |
| 8b — Signing / binary protection | M8; M7 Insufficient Binary Protections | The application owns release signing, native shrinking, Dart obfuscation and symbol retention. Never fall back to debug signing for distribution. | Inspect the commands that produce the distributed artifact, its signature and debug settings. A PR smoke-build flag does not configure a separate store lane. |
| 8c — Diagnostics | M6; M9; MASVS-STORAGE-2 | `CcLoggerExtension.Log()` returns before formatting outside debug mode or when `CcSdkConfig.current.enableLogger` is false, including `hasLargeString`. Diagnostic reporters and crash files are separate paths. | The logger guard is not automatic redaction for other reporters. Review payloads, local state, retention and successful-upload cleanup independently. |

## Relay contract

The Firebase adapter attaches available App Check and authentication tokens.
It sends `{channel, text}` to the injected callable and reports success only
for `{ok: true}`. Text is bounded to 3500 UTF-16 code units without splitting
a surrogate pair. Transient rejection backs off independently for each channel.

This adapter does not supply server-side identity policy, durable deduplication,
shared quotas or exactly-once delivery. The host app must define those guarantees
and preserve its supported guest/user flows. Keep webhook credentials out of
client source, dart-defines, examples and distributed binaries.

## Applying the checklist to another project

1. Configure SDK logging through the app composition root; review all diagnostics
   for credentials and private content.
2. Wire capability interfaces through constructor injection. Supply app-owned
   relay and transport settings without introducing app configuration into core.
3. Inventory endpoints, WebViews and permissions before changing their policies.
4. Define backup, recovery and key lifecycle together. If existing stores need
   migration, verify persisted records and recovery before enabling normal access.
5. Verify backend authorization independently of client guards and rollout flags.
6. Inspect every distribution lane for signing, protection flags and symbol
   handling; run affected analyzers/tests and record their actual revision.
7. Keep local tests, emulator checks, native acceptance and production deployment
   evidence separate. Record untested controls and accepted exceptions explicitly.

The integration record for a consuming app must include its own source links,
acceptance checks and outstanding release gates. Do not copy one app's historical
test counts or production observations as evidence for another app.
