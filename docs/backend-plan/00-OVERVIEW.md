# Backend Plan — Overview (Task 2)

Status: **plan only — no backend code exists yet.**
The "Password & Security" screen (`fittrack/lib/presentation/screens/settings/password_security/`)
is fully wired to a **mock** provider (`kUseMockSecurityData` in
`presentation/providers/security_provider.dart`). Every simulated action carries a
`TODO(task2)` marker pointing at this folder. This plan describes exactly what to build to
replace the mock with a real Firebase backend, screen by screen.

Per-screen guides:

| Doc | Covers |
| --- | --- |
| `01-PASSWORD-SECURITY.md` | Password change (email code verification), create password, 2FA (email/SMS), Google/Apple link & unlink, sign-in methods, account activity log, account deletion |

## Why Firebase

- **Firebase Auth** owns identity: email/password accounts, Google/Apple federated sign-in,
  re-authentication, phone (SMS) verification for 2FA, multi-provider linking on one account.
- **Cloud Functions (callable)** own the sensitive flows that must never run on the client:
  generating and verifying the 6-digit change-password code, sending the email, enforcing
  rate limits and code expiry.
- **Cloud Firestore** stores the per-user, non-sensitive metadata the UI needs to render:
  the account activity log and 2FA enrollment state that is not derivable from Auth.

Everything else stays local (SQLite) as today — workout data is local-first; the backend only
covers identity and security metadata.

## Packages to add (with one-line justification, per AGENTS §2)

Add to `fittrack/pubspec.yaml` when task 2 starts, each with a justification comment:

| Package | Justification |
| --- | --- |
| `firebase_core` | Required to initialize Firebase before any Auth/Firestore use. |
| `firebase_auth` | Identity: email/password, Google/Apple providers, re-auth, phone auth for SMS 2FA. |
| `cloud_firestore` | Read/write the security activity log and 2FA enrollment metadata. |
| `cloud_functions` | Call the callable functions that issue/verify the 6-digit change-password code (code never touches client logic). |

Dev-only (tests, `dev_dependencies`):

| Package | Justification |
| --- | --- |
| `firebase_auth_mocks` | Unit/widget tests of the repository without a real Firebase project. |
| `fake_cloud_firestore` | Repository tests of the activity-log mapper and queries in memory. |

Google/Apple sign-in on the client (`google_sign_in`, `sign_in_with_apple`) is a separate
decision that belongs to the onboarding/auth workstream; this screen only **links/unlinks**
providers onto the account the user already signed in with, so it needs no sign-in SDK of its own.

## Project setup checklist (once)

1. Create the Firebase project, add an Android app with the real package name from
   `fittrack/android/app/build.gradle` (applicationId), download `google-services.json` into
   `fittrack/android/app/`.
2. Apply the `com.google.gms.google-services` plugin in `fittrack/android/app/build.gradle.kts`
   and the Google Services classpath in the project-level `build.gradle.kts`.
3. Enable **Email/Password** and **Google** and **Apple** providers in Firebase Auth → Sign-in method.
   Enable **Phone** only if SMS 2FA ships (it can be enabled later without code changes).
4. Enable **Firestore** in production mode, then apply the rules and indexes from
   `01-PASSWORD-SECURITY.md` (§6).
5. Deploy the Cloud Functions from `01-PASSWORD-SECURITY.md` (§5).
6. Run `flutterfire configure` (or hand-write `lib/firebase_options.dart`) so `DefaultFirebaseOptions`
   exists; wire `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `main()`
   **before** `runApp`, gated so debug/mock builds still work without the file (see §7 rollout).

## Architectural rules for the implementation

- New persistence mapping lives in the **data layer** (mappers + DTOs), never as JSON annotations
  on domain entities (AGENTS §3).
- Presentation talks to abstract interfaces in `domain/repositories/`; Firebase implementations
  live in `data/repositories/firebase/` and are injected through Riverpod providers.
- The mock repository must be **unreachable in release builds** (AGENTS §3): keep the existing
  `kUseMockSecurityData` (`!bool.fromEnvironment('dart.vm.product')`) gate at the provider-wiring
  level, and assert in a test that release builds never construct it.
- Low-level errors (FirebaseAuthException, functions HttpsException) are mapped to typed failures
  at the data boundary; the UI already renders friendly `FtError` copy and must never see raw
  exception text (AGENTS §4).
- No personal data in logs (AGENTS §10). Log `code` values only, never emails or UIDs in print/logger
  output beyond the bare minimum needed in debug.
