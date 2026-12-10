# My Page, tutorials and generated preference text

Follow-up to the pending fixed-English UI work. The API request language is now passed for favorite-based text diagnosis and seven-pick preview/registration. Companion server branch: codex/english-overview-stability-20261210; docs/MYPAGE_PREFERENCE_LOCALE_20261210.md in molasoft-ai-central.

- The actual Home tutorial is tested through all eight steps, including the expanded English capture actions. My Page is tested through all five/six steps, with and without the map, in both languages. Every English overlay title, body and button is inspected for remaining Japanese text.
- Existing My Page fixed labels use localized resources. Added bindings for monthly-limit/analysis/translation errors; numerical taste axes and manually entered preferences are unchanged.
- Favorite-based diagnosis requests selected-locale output. Seven-pick analysis requests and registration do the same. Cached monthly pick explanations can be translated without recomputing profiles or consuming another monthly analysis on the server.
- Existing saved freeform preferences may be user-written; they are not automatically translated or overwritten. Original sake/brewery names and user notes are preserved.
- Test fixture: a bottom spacer allows the final Home section to scroll to its requested alignment; the original top-position assertion is preserved. Brand-guide expectation updated to SAKE MIKKE. No product navigation changes were made to fix this fixture.

Validation: 24 app tests passed (locale payload contracts, complete tutorials, quota/error preservation, picks and fixed UI). flutter analyze has no errors (existing diagnostics remain); production-mode unsigned iOS build succeeds. Server companion has 15 passing tests and a successful TypeScript build.

No upload, production server deployment or production-store publication performed. TestFlight 218 remains unchanged. App and server updates must both be released before claiming production English generation works. Provider-backed generation itself is mocked in tests; production-provider behavior remains deployment QA.
