# Scan English labels and partial-face gate

Build224, based on223 (`b1ec5be`, release6b6fa74). Fixes user screenshots dated21:55–21:56JST.

- Scan record header, place chooser, completion/progress, save/open buttons and all predefined memo tags use locale labels. Stored canonical Japanese tags and personal notes remain unchanged.
- Candidate origin badges and source caption localized. Registered candidates asynchronously fetch existing localized overview fields (name/brewery/type), polling only pending translation every2seconds up to30times; no trackView, no scan/confirmation delay, no canonical mutation. Japanese UI makes no extra requests. Disposal/product/locale changes cancel stale display updates. Original seller title remains original evidence, under localized source caption. Candidate IDs, image fallbacks, order, selection and confirmation stay the same.
- Backend `fc670764` changes face gate from any annotation to high-confidence visible eye+nose+mouth. Back-of-head/weak/chin-only/off-image geometry allowed; clear frontal/profile faces still rejected. Same Vision call, up to10 annotations, bounded photo-header dimensions, no new dependency/migration.
- English names are retained if another translated specification fails validation. Field whitelist/numeric checks stay in place; valid English is display-only.

Validation:51 related client tests pass (scan/localization/tags/candidate polling/canonical identity/disposal/Japanese/no extra request, overview retention, diagnostics and bulk results). Analyzer0errors with existing414warnings/info. Backend713integrity and4HTTP dependency tests pass. The broader detail widget suite has7 existing failures: the same named7 fail with the pre-change shared localization file; no claim that the full app suite passes. Evidence `/tmp/sake-face-ui-final-tests.log`, `/tmp/sake-face-detail-baseline-tests.log`, `/tmp/sake-face-ui-tests.log`, `/tmp/sake-face-integrity.log`.

Actual falsely rejected face photos were not supplied; real Vision accuracy on those specific pictures remains for user device recheck. Do not claim the heuristic eliminates all false positives.
