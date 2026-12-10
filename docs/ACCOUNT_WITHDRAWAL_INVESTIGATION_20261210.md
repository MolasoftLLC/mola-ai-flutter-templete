# Account withdrawal investigation — 2026-12-10

## Authorization and boundary

The operator asked to investigate a contact-form report that in-app withdrawal did not finish. They explicitly instructed not to delete the account or photos, then clarified that the requester may want an operator-assisted deletion or a repair followed by self-service withdrawal. Continue investigation only. No customer deletion, disablement, password/token change, re-registration, S3 deletion, database cleanup, outbound email or store submission change was performed. Do not turn this investigation into a deletion job or deploy a deletion action without the person's/owner's clarified instruction.

Mail was read through the authorized Gmail connection; target email was matched privately to an email-verified Firebase password account. Identifiers/contact text are intentionally omitted here. iOS/Android was not supplied and is not inferred.

## Observed production state (read-only)

At2026-12-10T14:07Z, Firebase account exists and is enabled, while its sake_users row is absent. Same-UID records remain:1sake_user_recommendations row and6confirmed-account usage events. These were not changed. Confirmed-account logs can be newly written while Firebase login survives even after application-data deletion.

Sanitized historical server logs show two prior successful application-account deletion responses, at2026-12-10T00:36:27Z and00:48:11Z. Between them a registration event matches the username in the contact request. Both deletion logs report0saved records and0managed saved images. These events predate the investigation. They prove the backend step returned success, not that Firebase authentication or every image object was removed. No real image was fetched, deleted or altered; complete image-object inventory is not established.

Published privacy HTML was fetched and byte-matched to API assets/sakepedia-privacy.html. It describes account-associated record/photo cleanup, with stated retention exceptions; earlier model-training results cannot be retroactively undone. This investigation does not change terms or execute any cleanup.

## Reproduced client defect

Current auth_notifier.dart:308 calls `read<SakeStampStore>().clearDeletedAccount(uid)` after the server deletion succeeds but BEFORE the try/catch around `deleteCurrentUser()`.

In config/di_container.dart the StateNotifierProvider<AuthNotifier,AuthState> precedes ChangeNotifierProxyProvider<AuthState,SakeStampStore>. The AuthNotifier locator cannot access that descendant dependency, although a child UI context can. Consequently this lookup throws `DependencyNotFoundException<SakeStampStore>` and Firebase deletion is never called. The account-settings handler awaits this future without try/finally, so its processing state can remain enabled indefinitely.

Reproduction uses the actual AuthNotifier/StateNotifierProvider with the production provider ordering and fake auth/server repositories. It confirms successful fake reauthentication, exactly1fake server deletion, a missing-stamp dependency exception, and0fake Firebase deletion calls. It touches no real service. The backend/Firebase split observed for this case is consistent with the reproduced bug; no client-device stack trace was supplied, so do not claim an observed stack trace from the requester.

The stamp cleanup line was introduced in commit96069005 (2026-10-30). It remains in submitted5.1.5(225); both platforms share this Flutter path. No review was cancelled and no replacement build submitted during this investigation.

## Other confirmed failure paths

- Server controller returns404when sake_users is absent; the client treats this as fatal and never proceeds to Firebase deletion. A partial attempt therefore cannot reliably resume.
- Backend deletes DB rows before S3 cleanup. S3 failure then returns500after the DB commit, losing the ordinary retry path.
- sake_user_recommendations is not included in the repository's account cleanup. Existing confirmed usage is deleted at the time of the attempt, but further events can arrive while authentication survives.

## Repair plan, not applied

1. Remove the descendant-provider lookup from the critical auth path. Obtain the local stamp store in an appropriate scope / inject a cleanup service with a valid lifecycle. Separate local-cache cleanup errors from remote/Firebase deletion so a local failure cannot strand authentication. Preserve stamp sync safety.
2. Always settle the deletion screen state with try/finally and a meaningful failure message; never report completed until required steps are confirmed.
3. Make an authenticated person's repeated withdrawal request resumable when the application row is already absent. Retain a durable scoped cleanup manifest/phase status before removing DB ownership records, retry only that person's remaining cleanup, and cover recommendation/related records. Do not globally translate every404 into deletion success or erase all users automatically.
4. Validate interrupted/repeated deletion, auth failure, cache failure, S3 failure and cross-account isolation using fakes/test DB. Real customer data remains unchanged.
5. Clarify whether this requester wants operator-assisted deletion or to retry withdrawal personally after a corrected release. Any actual cleanup awaits that clarification; do not send a reply automatically.

## Evidence

- `diagnostics/account_deletion_scope_repro_test.dart`, explicit reproduction test passed1case. This is an investigation asserting the current defect, intentionally outside the default test directory. Replace with a success regression test when fixing; it is not an expected application invariant.
- Local sanitized outputs: /tmp/sake-withdrawal-readonly.log and /tmp/sake-withdrawal-scope-repro.log. Read-only diagnostic scripts ran as separate server processes. No rollback-delete simulation or mutating maintenance script was run.
- Runtime source files are unchanged. This report and isolated reproduction are the only workspace additions.

## Follow-up implementation

The above describes the pre-fix investigation snapshot. The provider reproduction has now been replaced by regression tests under `test/`. See [repair and validation](ACCOUNT_WITHDRAWAL_FIX_20261210.md) for the implemented, locally tested changes. No runtime deployment or actual customer deletion has occurred.
