import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// flutter_riverpod hides `Override` from its public API; riverpod_annotation
// re-exports the exact same declaration.
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import 'package:fittrack/presentation/providers/security_provider.dart';
import 'package:fittrack/presentation/screens/settings/password_security/password_rules.dart';
import 'package:fittrack/presentation/screens/settings/password_security/password_security_screen.dart';
import 'package:fittrack/presentation/screens/settings/password_security/widgets/otp_widgets.dart';
import 'package:fittrack/presentation/screens/settings/password_security/widgets/password_verification_modal.dart';
import 'package:fittrack/presentation/widgets/ft_primary_button.dart';

/// Redesign tests for the Password & Security settings screen (task 1 — mock
/// backend, Firebase lands in task 2 / `docs/backend-plan/`).
///
/// Harness rules:
/// * The default tests run on the debug-only mock account from
///   [securityProvider]; flow-specific tests override the provider.
/// * The OTP modal owns a 1-second periodic countdown — NEVER call
///   [WidgetTester.pumpAndSettle] while it is open. Use bounded pumps and
///   close the modal first.
/// * Mock actions resolve through `Future.delayed`; every one is flushed with
///   a bounded pump before asserting.

/// Release-like account: no email, no password, no linked provider, no log.
class _EmptySecurityNotifier extends SecurityNotifier {
  @override
  SecurityState build() => const SecurityState();
}

/// Account signed in with Google that has no password yet (flow 1 — the
/// Create Password variant of the card).
class _FederatedSecurityNotifier extends SecurityNotifier {
  @override
  SecurityState build() => const SecurityState(
    accountEmail: 'federated@example.com',
    hasPassword: false,
    googleLinked: true,
  );
}

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester, {
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = const Size(400, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final ProviderContainer container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: PasswordSecurityScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Types the 6 digits of a one-time code into the open OTP modal.
Future<void> _enterOtp(WidgetTester tester, String code) async {
  final Finder boxes = find.byType(OtpDigitBox);
  expect(boxes, findsNWidgets(6));
  for (int i = 0; i < 6; i++) {
    await tester.enterText(boxes.at(i), code[i]);
  }
  await tester.pump();
}

/// Matches the masked email target inside the modal's `Text.rich` body.
Finder _richTextContaining(String needle) => find.byWidgetPredicate(
  (widget) =>
      widget is Text && widget.textSpan?.toPlainText().contains(needle) == true,
);

/// Lets the 4s SnackBar auto-dismiss timer fire and its exit animation settle
/// so no timers are pending when the test ends.
Future<void> _letSnackbarsClose(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  group('PasswordRules (pure logic)', () {
    test('maps every score to a label', () {
      expect(const PasswordRules('').label, 'Enter Password');
      // Regression: a non-empty password meeting no rule used to be labelled
      // "Very Strong" because score 0 fell into the default branch.
      expect(const PasswordRules('abc').label, 'Weak');
      expect(const PasswordRules('abcdefgh1').label, 'Fair');
      expect(const PasswordRules('abcdefg1A').label, 'Strong');
      expect(const PasswordRules('Abcdefg1!').label, 'Very Strong');
    });

    test('validates strength and confirmation matching', () {
      expect(const PasswordRules('Abcdefg1!').isStrong, isTrue);
      expect(const PasswordRules('password').isStrong, isFalse);
      expect(
        const PasswordRules('Abcdefg1!').matchesConfirmation('Abcdefg1!'),
        isTrue,
      );
      expect(
        const PasswordRules('Abcdefg1!').matchesConfirmation('Abcdefg1'),
        isFalse,
      );
      expect(const PasswordRules('').matchesConfirmation(''), isFalse);
    });
  });

  group('maskEmailForDisplay', () {
    test('masks only the local part of an address', () {
      expect(
        maskEmailForDisplay('dineth.athlete@example.com'),
        'din***@example.com',
      );
      expect(maskEmailForDisplay('ab@x.com'), 'ab***@x.com');
      expect(maskEmailForDisplay(''), 'your account email');
      expect(maskEmailForDisplay('no-at-sign'), 'your account email');
    });
  });

  group('Password & Security screen', () {
    testWidgets('renders the header and all four sections', (tester) async {
      final ProviderContainer container = await _pumpScreen(tester);

      // Header (Category A: back button + title + in-header bell).
      expect(find.text('Password & Security'), findsOneWidget);
      expect(find.text('Manage credentials & account safety'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);

      // 1. Change Password card.
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Requires your current password'), findsOneWidget);
      expect(find.text('Existing Password'), findsOneWidget);
      expect(find.text('New Password'), findsOneWidget);
      expect(find.text('Confirm New Password'), findsOneWidget);
      expect(find.text('forgot?'), findsOneWidget);
      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Password Strength:'), findsOneWidget);
      expect(find.text('Enter Password'), findsOneWidget);
      expect(find.text('8+ characters'), findsOneWidget);
      expect(find.text('At least 1 number'), findsOneWidget);
      expect(find.text('Upper & lowercase'), findsOneWidget);
      expect(find.text('Special symbol (!#\$)'), findsOneWidget);
      expect(
        find.text('Will prompt for a 6-digit email confirmation code'),
        findsOneWidget,
      );

      // 2. Two-Factor Authentication card.
      expect(find.text('Two-Factor Authentication (2FA)'), findsOneWidget);
      expect(
        find.text('Add an extra layer of security to your athlete account'),
        findsOneWidget,
      );
      expect(find.text('Email Authentication'), findsOneWidget);
      expect(
        find.text('Send 6-digit one-time code to dineth.athlete@example.com'),
        findsOneWidget,
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('SMS / Text Message'), findsOneWidget);
      expect(
        find.text('Send instant verification codes to your phone'),
        findsOneWidget,
      );
      expect(find.text('Configure'), findsOneWidget);

      // 3. Linked Accounts card.
      expect(find.text('Linked Accounts'), findsOneWidget);
      expect(
        find.text('Quick sign-in with verified third-party providers'),
        findsOneWidget,
      );
      expect(find.text('Google Account'), findsOneWidget);
      expect(find.text('dineth.athlete@example.com'), findsNWidgets(2));
      expect(find.text('Unlink'), findsOneWidget);
      expect(find.text('Apple ID'), findsOneWidget);
      expect(find.text('Sign in with Apple'), findsOneWidget);
      expect(find.text('Connect'), findsOneWidget);

      // 4. Activity log with the 4 mock events.
      expect(find.text('RECENT ACTIVITY LOG'), findsOneWidget);
      expect(find.text('4 Events'), findsOneWidget);
      expect(find.text('Password Changed'), findsOneWidget);
      expect(find.text('New Apple Device Login'), findsOneWidget);
      expect(find.text('New Android Device Login'), findsOneWidget);
      expect(find.text('Google Account Linked'), findsOneWidget);

      // 5. Security email alerts strip.
      expect(find.text('Security Email Alerts'), findsOneWidget);
      expect(find.text('Configured'), findsOneWidget);

      expect(container.read(securityProvider).activities, hasLength(4));
    });

    testWidgets('strength meter reacts to every keystroke', (tester) async {
      await _pumpScreen(tester);

      expect(find.text('Enter Password'), findsOneWidget);

      // Score 0 — never claim "Very Strong" for a weak password.
      await tester.enterText(find.byType(TextField).at(1), 'abc');
      await tester.pump();
      expect(find.text('Weak'), findsOneWidget);

      // Length + digit → score 2.
      await tester.enterText(find.byType(TextField).at(1), 'abcdefgh1');
      await tester.pump();
      expect(find.text('Fair'), findsOneWidget);

      // All four rules → score 4.
      await tester.enterText(find.byType(TextField).at(1), 'Str0ng!Pass');
      await tester.pump();
      expect(find.text('Very Strong'), findsOneWidget);

      // Cleared field returns to the empty label.
      await tester.enterText(find.byType(TextField).at(1), '');
      await tester.pump();
      expect(find.text('Enter Password'), findsOneWidget);
    });

    testWidgets('invalid submit shows inline errors and no code modal', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(tester);

      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Reset Password'));
      await tester.pump();

      expect(find.text('Enter your current password.'), findsOneWidget);
      expect(
        find.text(
          'Use 8+ characters with upper and lowercase letters, a number and a symbol.',
        ),
        findsOneWidget,
      );
      expect(find.text("Passwords don't match."), findsOneWidget);
      // Nothing may be sent to the backend before validation passes.
      expect(find.text('Verify Password Reset'), findsNothing);
      expect(container.read(securityProvider).isRequestingCode, isFalse);

      // Typing clears the stale error for that field.
      await tester.enterText(find.byType(TextField).at(0), 'OldPass!1');
      await tester.pump();
      expect(find.text('Enter your current password.'), findsNothing);
    });

    testWidgets('"forgot?" sends a password reset link', (tester) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('forgot?'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        find.text('Password reset link sent to dineth.athlete@example.com.'),
        findsOneWidget,
      );
      await _letSnackbarsClose(tester);
    });

    testWidgets('change password: 6-digit code flow logs a new event', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(tester);

      await tester.enterText(find.byType(TextField).at(0), 'OldPass!1');
      await tester.enterText(find.byType(TextField).at(1), 'Str0ng!Pass');
      await tester.enterText(find.byType(TextField).at(2), 'Str0ng!Pass');
      await tester.pump();
      expect(find.text('Very Strong'), findsOneWidget);

      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Reset Password'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500)); // mock code request
      await tester.pump(const Duration(milliseconds: 400)); // modal (280ms)

      // Modal content.
      expect(find.text('Verify Password Reset'), findsOneWidget);
      expect(_richTextContaining('din***@example.com'), findsOneWidget);
      expect(find.textContaining('Expires in'), findsOneWidget);
      expect(find.text('Resend Code'), findsOneWidget);
      expect(find.text('Confirm & Update Password'), findsOneWidget);

      // Fewer than 6 digits is rejected without touching the backend.
      await tester.tap(
        find.widgetWithText(FtPrimaryButton, 'Confirm & Update Password'),
      );
      await tester.pump();
      expect(find.text('Enter all 6 digits.'), findsOneWidget);

      // Resend resets the code and the expiry.
      await tester.tap(find.text('Resend Code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('A new code was sent.'), findsOneWidget);

      // Correct code → password applied and the modal closes.
      await _enterOtp(tester, '482913');
      await tester.tap(
        find.widgetWithText(FtPrimaryButton, 'Confirm & Update Password'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500)); // mock verify
      await tester.pump(const Duration(milliseconds: 400)); // exit animation
      expect(find.byType(OtpDigitBox), findsNothing); // countdown disposed

      // Snackbars are queued: the earlier "A new code was sent." snack must
      // run its 4s auto-dismiss before the success snack enters the tree.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Password updated.'), findsOneWidget);
      expect(container.read(securityProvider).hasPassword, isTrue);
      expect(
        container.read(securityProvider).activities.first.title,
        'Password Changed',
      );
      expect(find.text('5 Events'), findsOneWidget);
      expect(find.text('Password Changed'), findsNWidgets(2));
      // The form is cleared after a successful update.
      expect(find.text('Enter Password'), findsOneWidget);

      await _letSnackbarsClose(tester);
    });

    testWidgets('federated account gets the Create Password flow end to end', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(
        tester,
        overrides: [
          securityProvider.overrideWith(() => _FederatedSecurityNotifier()),
        ],
      );

      // No password yet → no current-password field, card says Create.
      expect(find.text('Existing Password'), findsNothing);
      expect(find.text('forgot?'), findsNothing);
      expect(find.text('Create Password'), findsNWidgets(2));
      expect(
        find.text('Choose a password for federated@example.com'),
        findsOneWidget,
      );
      expect(find.text('No security activity yet'), findsOneWidget);
      expect(find.text('0 Events'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Str0ng!Pass');
      await tester.enterText(find.byType(TextField).at(1), 'Str0ng!Pass');
      await tester.pump();

      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Create Password'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500)); // mock code request
      await tester.pump(const Duration(milliseconds: 400)); // modal (280ms)

      expect(find.text('Create Your Password'), findsOneWidget);
      expect(_richTextContaining('fed***@example.com'), findsOneWidget);
      expect(find.text('Confirm & Create Password'), findsOneWidget);

      await _enterOtp(tester, '730154');
      await tester.tap(
        find.widgetWithText(FtPrimaryButton, 'Confirm & Create Password'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OtpDigitBox), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text('Password created.'), findsOneWidget);
      expect(container.read(securityProvider).hasPassword, isTrue);
      expect(find.text('Password Created'), findsOneWidget);
      expect(find.text('1 Event'), findsOneWidget);
      // The card switched to the regular change-password flow.
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Existing Password'), findsOneWidget);
      expect(find.text('Create Password'), findsNothing);

      await _letSnackbarsClose(tester);
    });

    testWidgets('empty account shows real empty states only', (tester) async {
      await _pumpScreen(
        tester,
        overrides: [
          securityProvider.overrideWith(() => _EmptySecurityNotifier()),
        ],
      );

      expect(find.text('dineth.athlete@example.com'), findsNothing);
      expect(find.text('Security Email Alerts'), findsNothing);
      expect(find.text('Existing Password'), findsNothing);
      expect(find.text('Create Password'), findsNWidgets(2));
      expect(find.text('Choose a password for your account'), findsOneWidget);
      expect(
        find.text('Send a 6-digit one-time code to your account email'),
        findsOneWidget,
      );
      expect(find.text('Active'), findsNothing);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Connect'), findsNWidgets(2));
      expect(find.text('0 Events'), findsOneWidget);
      expect(find.text('No security activity yet'), findsOneWidget);
      expect(
        find.text(
          'Sign-ins, password changes and two-factor updates will appear here.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('unlink guard keeps at least one sign-in method', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(
        tester,
        overrides: [
          securityProvider.overrideWith(() => _FederatedSecurityNotifier()),
        ],
      );

      // Federated-only account: unlinking Google would lock the user out.
      await tester.tap(find.text('Unlink'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text(
          'Set a password or link another account before unlinking Google.',
        ),
        findsOneWidget,
      );
      expect(find.text('Unlink Google Account?'), findsNothing);
      expect(container.read(securityProvider).googleLinked, isTrue);

      await _letSnackbarsClose(tester);
    });

    testWidgets('connecting Apple links the provider and logs it', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(
        tester,
        overrides: [
          securityProvider.overrideWith(() => _FederatedSecurityNotifier()),
        ],
      );

      expect(find.text('Connect'), findsOneWidget); // Apple only

      await tester.tap(find.text('Sign in with Apple'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(container.read(securityProvider).appleLinked, isTrue);
      expect(find.text('Connect'), findsNothing);
      expect(find.text('Apple account linked.'), findsOneWidget);
      expect(find.text('Apple Account Linked'), findsOneWidget);
      expect(find.text('1 Event'), findsOneWidget);

      await _letSnackbarsClose(tester);
    });

    testWidgets('email 2FA toggles off from the confirmation sheet', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(tester);
      expect(find.text('Active'), findsOneWidget);

      await tester.tap(find.text('Email Authentication'));
      await tester.pumpAndSettle();
      expect(find.text('Email authentication'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(FtPrimaryButton, 'Turn off email authentication'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(container.read(securityProvider).emailTwoFactorActive, isFalse);
      expect(find.text('Email authentication turned off.'), findsOneWidget);
      expect(find.text('Enable'), findsOneWidget); // row chip flipped
      expect(find.text('Email authentication disabled'), findsOneWidget);
      expect(find.text('5 Events'), findsOneWidget);

      await _letSnackbarsClose(tester);
    });

    testWidgets('SMS setup validates the phone before requesting a code', (
      tester,
    ) async {
      final ProviderContainer container = await _pumpScreen(tester);

      await tester.tap(find.text('Configure'));
      await tester.pumpAndSettle();
      expect(find.text('SMS authentication'), findsOneWidget);

      // Too-short number is rejected inline.
      await tester.enterText(find.byType(TextField).last, '123');
      await tester.pump();
      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Send code'));
      await tester.pump();
      expect(find.text('Enter a valid phone number.'), findsOneWidget);

      // Valid number → code modal for the number's last four digits.
      await tester.enterText(find.byType(TextField).last, '+94 71 234 5678');
      await tester.pump();
      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Send code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500)); // mock request
      await tester.pump(const Duration(milliseconds: 400)); // modal (280ms)

      expect(find.text('Verify Phone Number'), findsOneWidget);
      expect(_richTextContaining('ending in 5678'), findsOneWidget);
      expect(find.text('Confirm & Enable SMS'), findsOneWidget);
      expect(find.byType(OtpDigitBox), findsNWidgets(6));

      // Cancelling leaves SMS 2FA untouched.
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OtpDigitBox), findsNothing);
      expect(container.read(securityProvider).smsTwoFactorActive, isFalse);
      expect(find.text('Configure'), findsOneWidget);
    });
  });
}
