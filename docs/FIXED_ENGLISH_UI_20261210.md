# SAKE MIKKE in-app logo and fixed English UI

## Base and scope

Based on delivered TestFlight 5.1.5 (218), commit `005c487`. This follow-up contains the user-requested in-app logo correction and English display work; it is not included in already uploaded 218.

- Adopted the exact borderless image supplied by the user: [Drive source](https://drive.google.com/file/d/1erI7emUTFbWo0E-13wNrX1PatYxwu2jP/view?usp=drivesdk). Stored unchanged as `assets/images/sake_mikke_logo.png`. `SakeBrandLogo` is shared by the home header, startup prompt and license page. Following user approval for deterministic image processing, it now uses `sake_mikke_logo_white.png`: original foreground geometry extracted by the red-channel contrast between navy (<32) and cream (>220), recolored to pure RGB white with genuine alpha transparency, with a 4% transparent margin. The original image remains untouched. PNG channels and decoded widget rendering were verified; no generative variant was adopted. The launcher icon and old-to-new notice images remain separate and unchanged.
- Ported the existing English product/detail implementation `72fed0d` onto 218 as `db696d7`, preserving the current preference calculation and new app name during conflicts. This includes display-only localized product payload handling; canonical fields used to save records remain unchanged. No backend deployment was performed.
- Added localized bindings for fixed UI labels across home, My Page, seven picks, search, menu candidates, label capture, consent/errors, map controls, comparisons, tutorials and timeline actions.
- English mode renders text headings instead of Japanese illustrated headings. Source sake names, brewery names, personal notes and community content retain their identity and are not passed through a general translation service.
- Locale-dependent labels are looked up during build so switching language refreshes the visible UI. User data, preferences, authentication, quotas, analysis model selection and app IDs are not changed by these fixed-label bindings.
- Updated Japanese test fixtures to explicitly select Japanese and supported locales instead of relying on formerly hardcoded Japanese labels under an English default locale.

## Verification

100 targeted tests: 98 UI/model/flow tests plus 2 detail-page language-switch/polling tests. Includes both languages, live locale switching, canonical data preservation, brand image decoding, English artwork replacement, small-screen comparison cart, rename lifecycle, picks, menu/photo flow, label camera, place registration and map favorites.

iOS production-mode build without signing is checked locally. No upload, production review submission, Android release or server deployment is part of this follow-up yet. Build version has not been advanced from 218; an unused new build number must be selected before any future upload.

The existing full detail test suite and the home tutorial position assertion have known baseline failures recorded in `ENGLISH_PRODUCT_DISPLAY_20261210.md` and the 218 release note. This validation does not claim the entire repository test suite is green.

[Header and English headings preview](qa/sake-mikke-header-english-20261210.png) uses the real logo, section-title and pick-heading widgets in a small test layout; it is not a screenshot of the full home page. A test font is used for readability.

Evidence logs: `/tmp/sake-fixed-final-tests.log`, `/tmp/sake-fixed-final-detail-tests.log`, `/tmp/sake-fixed-final-analyze.log`, `/tmp/sake-fixed-final-ios.log`.
