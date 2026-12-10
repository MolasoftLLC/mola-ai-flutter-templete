# Self-service withdrawal repair — 2026-12-10

Status: implemented and tested locally; NOT deployed, migrated, uploaded or submitted. Submitted iOS/Android 5.1.5 (225) remains unchanged. No real person's account, credentials, records or images were modified. No customer reply was sent.

## Behavior

- Remove the AuthNotifier lookup of its descendant stamp provider. AccountSettings supplies the live stamp store from its valid UI scope; standalone cache removal is available as a fallback. Local cache errors do not strand Firebase authentication deletion.
- Preserve the password exactly as entered for reauthentication. Failed credentials prevent all deletion calls. Serialize deletion attempts and release the guard on every failure.
- Always settle the screen's processing state, including unexpected exceptions. Show localized failure text and allow an explicit retry. Firebase deletion follows confirmed server cleanup; a failed server response never counts as success.
- Server withdrawal accepts a retry even when the application user row was already removed. All cleanup is scoped to the verified Firebase UID; a different body UID is rejected.
- Persist a cleanup receipt and managed image/reference manifest in the same transaction that removes the owner's DB records. Resume remaining work on a subsequent explicit request. Retain a hashed tombstone, status and timestamps after completion, clearing the image manifest.
- Include recommendation/monthly-action rows, known managed label images, Product Search/GCS references and product display links to removed photos. Preserve unrelated catalog images and product identities. URL-only legacy records are deletable only for a configured storage origin and account-owned path.
- An authenticated account with a deletion receipt may retry withdrawal but cannot register itself again or start new authenticated writes. Existing in-flight requests are not forcibly killed; a final transactional drain catches records already committed before completion. No automatic worker executes account deletions.

## Validation

- Flutter: 20 related tests pass (5 auth-path regressions, account-settings error recovery, stamp persistence/sync). Uses fake authentication/HTTP and mock local preferences only.
- API: 724 integrity tests pass, including 9 new withdrawal cases for owner isolation, legacy partial retries, storage/GCS failure, leases/process restart, rollback safety, auth gate, UID validation, and legacy image ownership.
- API TypeScript build and frozen-admin boundary check pass.
- Flutter analyzer: no errors; existing repository lint findings remain. This change does not claim a clean repository-wide lint baseline.
- The former investigation-only bug assertion was replaced by production-order success/failure regression tests in `test/`.

## Rollout and boundaries

The server repair is in the sibling `sake-english-overview-api` worktree. Its migration must be applied before the new middleware starts. Apply only the new migration under the normal reviewed deployment procedure; do not run seeders or unrelated pending migrations. Leave the receipt table intact if application code is rolled back; the migration refuses rollback while pending work exists. Deploy compatible server code before a new mobile release.

Existing losses of image ownership metadata from earlier partial deletions cannot be reconstructed by this repair. Any investigation/removal of orphaned historical storage objects needs separate ownership evidence. This implementation has not inventoried or deleted the contact requester's storage objects. Operator-assisted deletion and an email reply still require clarification of the requester's intent; this repair does not perform either.
