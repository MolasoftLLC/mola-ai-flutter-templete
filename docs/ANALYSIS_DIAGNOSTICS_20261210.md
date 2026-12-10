# Analysis stop diagnostics

2026-12-10, based on build222 (2b38a40), next TestFlight build223.

Adds enum-only v4 usage tracing to label/menu/bulk-label flows. One flowID correlates ordered stage transitions, elapsed milliseconds, HTTP status and stop reason. No photo path/OCR text/product/venue/error message/token/rawUID is added. UI, recognition, ad reward completion and quota rules are unchanged.

Records explicit close/navigation/retake, connection loss/timeouts/server errors, face/non-sake/daily/saved limits, ad consent/load/show/reward/dismiss/no-reward/failure, background/resume, and waiting every30seconds in foreground. Active attempt snapshots and unsent events survive restart; next startup marks dangling attempts interrupted at their previous stage. Offline queue is bounded500events/7days, as before; permanently offline/force-killed devices without another launch remain unknown. Logs are queued asynchronously and never delay recognition for network submission.

Success keeps the existing definitions: label completion after confirmation/save; menu completion after name extraction, before all detail lookups. Recoverable label errors are step failures, not an additional terminal attempt; eventual success wins in the server start-cohort report. Bulk label is a separate mode per photo, not a count of a whole batch. Pre-start picker/crop abandonment is outside the start denominator.

Ad signals are side spans because OCR runs concurrently with ads. They can arrive after extraction success, so server adSignals includes both successful/unfinished attempts. Existing AdUtils completion behavior (reward-only) is unchanged; the diagnostics measure possible no-reward waits before prioritizing a fix. Do not assume this is the largest historical cause.

API counterpart: molasoft-ai-central `3736cabd`, six nullable usage columns, per-event ingest receipts, admin-authenticated `/admin/api/usage/analysis?windowDays=7`, and read-only `scripts/report-analysis-diagnostics.cjs`. Aggregate only; no flow IDs or individual users in reports. Old clients remain compatible but cannot provide retrospective detailed reasons.

Validation:77 tests passed across analytics privacy/identity/restart/terminal idempotency, label/menu retry, NDJSON disconnect, and bulk flows. Flutter analyzer has0errors (warning/info count improves from425to414 after added braces). Source and deployment/upload record are separate; do not infer distribution from this implementation note. Physical device tests remain with the user.
