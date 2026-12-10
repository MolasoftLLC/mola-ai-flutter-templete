# iOS and Android production review submission — 5.1.5 (225)

User explicitly requested both iOS/Android release review submission after TestFlight225. No new product changes or API deployment in this submission step. Source `c00aa7c`; build225 release note `607fee5`. Keeps all latest fixes. Google map base-label language synchronization remains unimplemented and is not advertised as fixed.

## iOS

- Previous public5.1.4; no pending review before work.225finished Apple processing and was confirmed `VALID`, `APP_STORE_ELIGIBLE` (not internal-only).
- Created5.1.5version `5803d797-da07-4129-b9ac-5478120d5c2a`, assigned existing build225 `7104ff88-1a19-4dde-a978-a8b4d7d4abc6`; no second upload.
- Existing Japanese description/support/keywords,6screenshots and review contact/demo login inherited. Credentials never printed/committed. Updated Japanese release notes for rename/English/batch analysis/recording fixes. Retained `AFTER_APPROVAL` release behavior.
- Review submission `625c8869-eeb9-4292-9eb4-219ac9ee6a60`, version item added, then `submitted=true` accepted. At2026-12-10T13:31:10Z (22:31:10JST), review state and version state both `WAITING_FOR_REVIEW`.

## Android

- Previous production217;225was not already uploaded. Built signed production AAB from same current source. Restored ignored signing and Maps configuration privately from existing release setup. Initial build with incomplete Maps config was discarded; only final verified bundle uploaded.
- Final versionName5.1.5/versionCode225, labelSAKE MIKKE; packageokinawa.molasoft_ai.sake. Resolved Maps key verified in final AAB bytes, matching Firebase package, ZIP integrity and signing verified. SHA256 `9e3659a5f866932a177c104d04f0c94b7044364751a2adc18bd4e9a0e93689e9`.
- Uploaded once using existing service account. Google returned225 and matching SHA256. Edit `10867509681750519735` set production release5.1.5(225), full release (`completed`), existing availability retained; Japanese and English release notes.
- Edit validation passed. Commit accepted with `changesNotSentForReview=false` and `changesInReviewBehavior=ERROR_IF_IN_REVIEW` (no cancellation of another review). A fresh edit read confirmed committed production225/completed; discarded that read-only edit.
- `completed` is the track rollout configuration, not evidence of approval/public availability. Google Play API accepted review submission; actual Console review queue/approval/publication was not visually verified. Console UI unavailable because Mac was locked and browser access unavailable; API completed the authorized submission without a login handoff.

## Evidence and verification

iOS persisted response evidence `/tmp/sake-store-submit-20261210/ios-submitted.json`, `ios-verified-submission.json`; Android `android-bundle225.json`, `android-committed.json`, `android-production-verified.json`. Directory0700 and files0600; review login details remain only in restricted local evidence, not this repo. API credentials outside checkout.

Android final build log `/tmp/sake-mikke-225-android-build-final.log`, signature log `/tmp/sake-android-225-signature.log`. Existing tests from implementation: client21relatedtests pass, analyzer0errors414existingwarning/info; backend715integrity+4HTTPdependency tests pass. No code changes required for submission, so did not rerun unchanged tests. iOS Maps/Firebase/archive checks retained from225upload. No waiting/polling for review completion; user request was submission.
