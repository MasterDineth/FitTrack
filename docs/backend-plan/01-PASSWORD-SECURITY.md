# Password & Security — Firebase Implementation Guide (Task 2)

Scope: replace the mock backend in
`fittrack/lib/presentation/providers/security_provider.dart` with a real Firebase Auth +
Firestore implementation. Read `00-OVERVIEW.md` first for packages and project setup.

**The UI must not change for this task.** All 13 files under
`lib/presentation/screens/settings/password_security/` already implement both account flows,
loading/error/empty states, and never hold passwords in provider state. Task 2 is: domain
interfaces → data implementations → provider rewiring → tests.

---

## 1. What exists today (the contract to keep)

`SecurityNotifier` exposes exactly the API the UI calls. Keep every signature identical; only
the bodies change from `_simulate()` to repository calls.

| Method | UI caller | Real behaviour |
| --- | --- | --- |
| `sendPasswordResetLink()` | "Forgot?" link in change-password card | `FirebaseAuth.sendPasswordResetEmail(email:)` |
| `requestSecurityCode()` | OTP modal "Send code"/resend, SMS sheet submit | Callable `requestSecurityCode` → emails a 6-digit code; sets `isRequestingCode` while in flight |
| `completePasswordUpdate({wasCreating})` | OTP modal submit after digits entered | Callable `verifyAndChangePassword` (verify code → reauth → `updatePassword`) |
| `setTwoFactor({channel, enabled})` | 2FA card switches / SMS sheet | Email: Firestore enrollment doc (+ later blocking function). SMS: `MultiFactorSession` + `enroll()` |
| `connectProvider(provider)` | Linked-accounts card "Connect" | `linkWithCredential` using the Google/Apple credential from the auth workstream |
| `disconnectProvider(provider)` | Linked-accounts card unlink | `user.unlink('google.com' \| 'apple.com')` with the `canUnlinkProvider` guard (already enforced in UI **and** re-enforced server-side) |

`SecurityState` fields map 1:1 to real sources:

| Field | Real source |
| --- | --- |
| `accountEmail` | `FirebaseAuth.instance.currentUser?.email` (federated accounts may have `null` email → UI already renders the empty/"not set" variant) |
| `hasPassword` | `user.providerData.any((p) => p.providerId == 'password')` |
| `googleLinked` / `appleLinked` | providerData contains `google.com` / `apple.com` |
| `emailTwoFactorActive` / `smsTwoFactorActive` | Firestore `users/{uid}.security.twoFactor` + `user.multiFactor.enrolledFactors` |
| `activities` | Firestore `users/{uid}/securityActivity`, newest first, capped at 50 |

Delete `_mockAccount`, `_kMockAccountHasPassword`, `_simulate()`, and `_event()` when rewiring.
Keep `kUseMockSecurityData` and the debug-only `_MockSecurityNotifier` **in a separate
`security_provider_mock.dart`** (see §7) so mocks stay out of release builds (AGENTS §3).

---

## 2. Domain layer (new files)

### `lib/domain/repositories/i_security_repository.dart`

```dart
/// Abstract contract for the Password & Security backend.
/// Presentation depends only on this — never on Firebase (AGENTS.md §3).
abstract interface class ISecurityRepository {
  /// Streams the signed-in account's security profile (email, linked
  /// providers, hasPassword, 2FA enrolment) plus the latest activity entries.
  Stream<SecurityProfileSnapshot> watchProfile();

  /// Sends a password-reset link to the signed-in account's email.
  Future<Either<SecurityFailure, Unit>> sendPasswordResetLink();

  /// Requests a 6-digit verification code (delivered by email or SMS).
  Future<Either<SecurityFailure, SecurityCodeChallenge>> requestSecurityCode({
    required SecurityCodePurpose purpose, // passwordChange | passwordCreate | smsVerify
  });

  /// Verifies [code] and, when valid, applies the new password after
  /// re-authenticating with [previousPassword] (required for password
  /// accounts; null for federated accounts with no password yet).
  Future<Either<SecurityFailure, Unit>> verifyAndSetPassword({
    required String challengeId,
    required String code,
    required String newPassword,
    String? previousPassword,
  });

  Future<Either<SecurityFailure, Unit>> setTwoFactor({
    required TwoFactorChannel channel,
    required bool enabled,
    String? phoneNumber, // required when enabling SMS
  });

  Future<Either<SecurityFailure, Unit>> connectProvider(
    LinkedProvider provider,
    OAuthCredential credential, // supplied by the auth workstream's sign-in helper
  );

  Future<Either<SecurityFailure, Unit>> disconnectProvider(
    LinkedProvider provider,
  );
}
```

Notes:

- Use the project's existing failure style (`SecurityFailure` sealed class mirroring other
  settings failures: `network`, `invalidCode`, `weakPassword`, `requiresRecentLogin`,
  `tooManyRequests`, `notLinked`, `server`). Typed failures only — no raw
  `FirebaseAuthException` strings reach the UI (AGENTS §4).
- `SecurityProfileSnapshot` is a plain domain value object (not an entity with JSON): email,
  hasPassword, linked providers, 2FA flags, `List<SecurityActivity>`.
- `SecurityActivity` already exists in `domain/entities/security_activity.dart` (enum
  `SecurityActivityKind { passwordChange, deviceLogin, providerLink, twoFactor }` + `platform`).
  No new JSON annotations on it (AGENTS §3).

---

## 3. Firestore data model

Collection (per user):

```
users/{uid}                                  # merged security profile document
  security:
    twoFactor:
      email: { enabled: bool, updatedAt: timestamp }
      sms:   { enabled: bool, phone: string, updatedAt: timestamp }
  updatedAt: timestamp

users/{uid}/securityActivity/{eventId}       # append-only activity log
  kind:        string   # 'passwordChange' | 'deviceLogin' | 'providerLink' | 'twoFactor'
  title:       string
  detail:      string   # UI's deviceInfo line
  status:      string   # 'Success' | 'Authorized' | 'Security update'
  platform:    string?  # 'Android' | 'iOS' | 'Web'  (deviceLogin only)
  source:      string?  # 'Active' | 'Removed' | ''   (providerLink only)
  createdAt:   timestamp
  expiresAt:   timestamp   # TTL field for auto-deletion (90 days)
```

Mapping rules (in `data/mappers/security_activity_mapper.dart`):

- Store **real timestamps**; format the relative label (`Just now`, `Today · 10:15 AM`,
  `Yesterday · 18:42`, `Oct 08 · 14:20`) in the mapper using `intl`, so the entity keeps its
  current `timestamp` string contract and no UI change is needed.
- `kind` string ↔ `SecurityActivityKind` conversion lives **only** in the mapper.
- Never store the email address inside activity docs (the UI composes the "…connected for
  sign-in" line from `SecurityState.accountEmail`, which comes from Auth).

Indexes & retention:

- Composite index: `securityActivity` → `createdAt` descending (single-field indexes are
  automatic; add explicitly if the console prompts when the query first runs).
- TTL policy on `expiresAt` so old events self-delete (privacy, AGENTS §10).

### Security rules (production)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read: if request.auth != null && request.auth.uid == uid;
      // Writes only ever come from the Admin SDK (callable functions).
      allow write: if false;

      match /securityActivity/{eventId} {
        allow read: if request.auth != null && request.auth.uid == uid;
        allow write: if false;
      }
    }
  }
}
```

`allow write: if false` is deliberate: every mutation goes through callable functions so
codes, rate limits and audit writes stay server-side (see §5). The client never writes its own
activity log.

---

## 4. Data layer

```
lib/data/
  datasources/security/
    security_remote_data_source.dart        # FirebaseAuth + Firestore + Functions calls
  repositories/firebase/
    firebase_security_repository.dart       # implements ISecurityRepository
  dtos/security_profile_dto.dart            # Firestore shape → DTO (json_serializable OK here)
  mappers/security_activity_mapper.dart      # Firestore doc ↔ SecurityActivity entity
```

Key implementation points for `FirebaseSecurityRemoteDataSource`:

- **Password change (existing password account):**
  1. `requestSecurityCode(purpose: passwordChange)` → callable `requestSecurityCode`.
     The function requires a Firebase ID token (read from `currentUser.getIdToken()`), checks
     rate limits, stores a **hashed** code (SHA-256 + per-user salt) with 5-min expiry in
     `users/{uid}.security.pendingCode`, and sends the email via the Functions email extension
     or SMTP. Returns `challengeId`.
  2. `verifyAndSetPassword(...)` → callable `verifyAndChangePassword`. Server verifies the
     hash + expiry, then responds with a short-lived `reauthTicket`. Client uses it to
     re-authenticate: build an `EmailAuthProvider.credential(email, previousPassword)` and call
     `user.reauthenticateWithCredential(credential)` (or exchange the ticket via
     `user.reauthenticateWithCustomCredential` if you implement custom-token reauth), then
     `user.updatePassword(newPassword)`. `updatePassword` throws
     `requires-recent-login` for stale sessions — the UI already maps this to the
     "verify it's you" path, so simply surface `SecurityFailure.requiresRecentLogin`.
  3. Server appends the `passwordChange` activity doc (never the client).
- **Create password (federated account):** same flow minus `previousPassword`; a federated
  sign-in counts as recent login, so `user.updatePassword(newPassword)` succeeds directly.
  Reject if the account already has a password (`hasPassword` re-checked server-side).
- **Reset link:** `FirebaseAuth.instance.sendPasswordResetEmail(email: currentEmail)`.
  For accounts with no email (Apple private relay edge case) return
  `SecurityFailure.noEmail`, which the UI shows inline.
- **SMS 2FA enrollment:** `user.multiFactor().getSession()` →
  `PhoneAuthProvider.verifyPhoneNumberForLinking(...)` →
  `user.multiFactor().enroll(PhoneMultiFactorInfo assertion, 'SMS')`. Disabling =
  `user.multiFactor().unenroll(factor)`. Mirror the state into
  `users/{uid}.security.twoFactor.sms` via a callable so the UI stream is cheap.
- **Email 2FA:** Firebase has no built-in email second factor. Scope for this task:
  enrollment state + toggle only (what the UI shows), enforced for sensitive actions by the
  code-verification step above. Sign-in-time enforcement (a `beforeSignIn` blocking function
  that challenges with an emailed OTP when `twoFactor.email.enabled`) is a **follow-up** —
  note it as `TODO` in the repository and do not claim the toggle protects sign-in until the
  blocking function ships (no fabricated status, AGENTS §10).
- **Provider link/unlink:** `connectProvider` takes an `OAuthCredential` produced by the auth
  workstream's sign-in helper (Google via `google_sign_in`, Apple via `sign_in_with_apple`);
  call `user.linkWithCredential(credential)`. Map `provider-already-in-use` to a friendly
  failure ("that Google account is already linked to another FitTrack account").
  `disconnectProvider` calls `user.unlink('google.com' | 'apple.com')` **and** re-checks
  `providerData.length > 1 || hasPassword` server rules-side; never trust the UI guard alone.

---

## 5. Cloud Functions (callable, Node 20 + TypeScript)

Functions needed (deploy with `firebase deploy --only functions`):

| Function | Trigger | Responsibility |
| --- | --- | --- |
| `requestSecurityCode` | callable | Rate-limit (max 3/10 min per uid+purpose), hash+store code (5-min TTL), send email/SMS, return `challengeId` |
| `verifyAndChangePassword` | callable | Verify hash + expiry, delete the pending code (single use), append activity doc, return reauth ticket |
| `appendSecurityEvent` | callable | Trusted server-side writes for link/unlink/2FA toggles (client calls after a successful Auth mutation) |
| `recordSignIn` | `beforeSignIn` blocking fn | Append `deviceLogin` activity (platform from the request, coarse location from IP → **city/country only**) |

Implementation notes:

- Codes: `crypto.randomInt(100000, 999999).toString()`, stored as
  `sha256(salt + code)` — never store or log the plaintext (AGENTS §10).
- Every callable starts with `assertAuthed(context)` (verifies `context.auth.uid`).
- Email content: plain sentence case, no jargon, subject "Your FitTrack verification code",
  states the code expires in 5 minutes.
- Location: at most "London, UK" granularity from the request IP; never store raw IPs.

---

## 6. Provider wiring

`lib/presentation/providers/security_provider.dart` becomes a thin wrapper:

```dart
@riverpod
class SecurityNotifier extends _$SecurityNotifier {
  @override
  SecurityState build() {
    final repo = ref.watch(securityRepositoryProvider); // see below
    ref.listen(repo.watchProfile(), (prev, next) { ... state = ... });
    return const SecurityState(); // first frame; stream fills it
  }
  // every method: map Either → state update / throw-friendly error for UI snackbars
}
```

- `securityRepositoryProvider` (in `presentation/providers/` wiring file — the **only** place
  allowed to import `data/`, AGENTS §3):

```dart
final securityRepositoryProvider = Provider<ISecurityRepository>((ref) {
  if (kUseMockSecurityData) return ref.watch(mockSecurityRepositoryProvider); // debug only
  return FirebaseSecurityRepository(ref.watch(securityRemoteDataSourceProvider));
});
```

- `SecurityNotifier` methods keep their exact signatures so zero screen files change.
  `isRequestingCode` stays the in-flight flag for the submit spinner.
- After any successful mutation, the Firestore stream refreshes `activities` automatically —
  no manual `invalidate` loops; do **not** push optimistic activity entries in release builds
  (the mock's `_event()` disappears with it).

---

## 7. Keeping mocks out of release builds (AGENTS §3)

1. Move `_mockAccount`, `_kMockAccountHasPassword` and the mock repository into
   `presentation/providers/security/security_provider_mock.dart` (or
   `data/repositories/mock/mock_security_repository.dart`), gated:
   `if (!kUseMockSecurityData) throw StateError('mock in release');` in its constructor.
2. `kUseMockSecurityData` stays `!bool.fromEnvironment('dart.vm.product')` in the wiring file.
3. Add a regression test asserting that building `FirebaseSecurityRepository` is selected when
   `kUseMockSecurityData` is false (flip via `bool.fromEnvironment` compile-time flag in a
   dedicated test target or test the wiring function with an injected flag).

---

## 8. Test plan (AGENTS §12)

- **Domain:** `SecurityFailure` mapping table unit tests (each `FirebaseAuthException.code` /
  Functions `https` error code → expected failure).
- **Data:** `FirebaseSecurityRepository` tests with `firebase_auth_mocks` +
  `fake_cloud_firestore`: code flow happy path, expired code, reused code, rate-limit error,
  `requires-recent-login`, unlink-last-method blocked, activity mapper round-trip (timestamps →
  formatted strings, kind ↔ enum), TTL field written.
- **Providers:** existing `ProviderContainer` pattern with an overridden
  `securityRepositoryProvider`; port the current mock-based tests so they keep passing.
- **UI:** the 11 widget tests in `test/password_security_redesign_test.dart` already cover the
  screen against the provider contract — they must stay green **unchanged** (proof the UI did
  not need edits). Only add tests for new error snackbars if any failure copy is new.

---

## 9. Rollout checklist

1. [ ] Packages from `00-OVERVIEW.md` added with justifications; `flutterfire configure`.
2. [ ] Domain interface + failures + snapshot type.
3. [ ] Firestore rules, indexes, TTL policy deployed.
4. [ ] Cloud Functions deployed; verify a code email arrives end-to-end from a device.
5. [ ] Data source + mapper + repository; repository tests green.
6. [ ] Provider rewired; mock moved behind `kUseMockSecurityData`; all `TODO(task2)` markers
       removed from `security_provider.dart`.
7. [ ] `flutter analyze` clean, full `flutter test` green, `DATA_MODEL.md` updated with the
       `users/{uid}` shape (AGENTS §11).
8. [ ] Manual device pass on a release-ish build: both account flows, 2FA toggles, link/unlink,
       activity log updates after each action.
