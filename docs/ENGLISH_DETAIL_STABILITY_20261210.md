# English detail display stability

## Observed production state

On 2026-12-10 the server source HEAD was `2d36253d`; its generated overview translation service was absent. Public `locale=en&enrich=false` overview responses for catalog samples 264 and 1438 had no locale, translation status or localizedSake projection. This inspection did not read personal records. Existing TestFlight 218 also predates the pending English display implementation.

The old client could show English scan/analysis text initially and then replace it with the canonical Japanese master. Refresh and analysis-completion paths also replaced the entire displayed overview. Locale changes notified widgets before saving the language that API requests resolve, allowing a new English screen to fetch with the prior Japanese preference.

## Client fix

- Retain previously visible English descriptive fields through a transient cache miss, only for the same product in English and only when the corresponding canonical source field is unchanged.
- Refresh profiles, numerical specs, provenance, images and community data from the new response; never retain these from an old display projection.
- New English takes precedence over retained English. Product changes, source text changes and a switch to Japanese prevent reuse. Canonical saved-record data remains untouched.
- Apply retention to first fetch/reload, background polling and Lens completion.
- Show existing English description while other fields are being translated, rather than hiding it or reverting to Japanese.
- Persist selected language before notifying locale listeners, preventing refetches with the previous request language.

## Server companion

Branch `codex/english-overview-stability-20261210` in molasoft-ai-central is based exactly on the inspected production commit, with only the previous overview translation patch and this cache-stability fix. It serves existing complete English analysis immediately without another AI call, displays partial English while translating missing fields, and preserves source-hashed translation data during subsequent analysis-cache writes. No schema migration is needed; numerical profiles, identity and personal content are excluded from translation.

## Validation and delivery

- Client: 24 locale/model/fixed-UI/rename tests and 3 real detail-widget tests pass, including English → temporary Japanese-only response → fresh English, source/product isolation and canonical preservation.
- iOS production-mode unsigned build succeeds. flutter analyze has no errors; existing warning/info diagnostics remain.
- Server: 9 translation/cache tests plus 38 controller/import regressions pass; TypeScript build and frozen-admin boundary checks pass. SQL cache merge is tested against an actual SQLite row in both write directions.
- No new TestFlight upload or production server deployment has been performed in this follow-up. Both app and server changes are needed before claiming end-to-end production recovery. Translation provider credentials/availability and real-device upgrade remain deployment verification.
