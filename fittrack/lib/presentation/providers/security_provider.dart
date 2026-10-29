import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/security_activity.dart';

part 'security_provider.g.dart';

/// Alias for [securityProvider] to support both naming conventions.
final securityNotifierProvider = securityProvider;

/// Task 1 of 2 — the Password & Security screen runs on an **in-memory mock
/// backend** until Firebase lands. The complete real implementation is
/// specified in `docs/backend-plan/`.
///
/// Sample account data only renders in debug/profile builds (AGENTS.md §10).
/// Release builds start from a plain empty [SecurityState] until a real data
/// source exists; every mutating call below is still simulated and marked
/// `TODO(task2)`.
const bool kUseMockSecurityData = !bool.fromEnvironment('dart.vm.product');

/// Flip to `false` to preview flow 1: an account signed in with Google/Apple
/// that has no password yet (the card then renders **Create Password** for
/// [SecurityState.accountEmail] instead of the change-password form).
const bool _kMockAccountHasPassword = true;

/// A third-party provider the account can sign in with.
enum LinkedProvider {
  google('Google'),
  apple('Apple');

  const LinkedProvider(this.label);
  final String label;
}

/// Channel used for two-factor verification codes.
enum TwoFactorChannel { email, sms }

/// State of the Password & Security screen. Holds account security data only —
/// passwords typed into the form never enter provider state (AGENTS.md §10).
class SecurityState {
  const SecurityState({
    this.accountEmail = '',
    this.hasPassword = false,
    this.googleLinked = false,
    this.appleLinked = false,
    this.emailTwoFactorActive = false,
    this.smsTwoFactorActive = false,
    this.isRequestingCode = false,
    this.activities = const [],
  });

  /// Email address of the signed-in account.
  final String accountEmail;

  /// `false` for a federated-only account (signed in with Google/Apple and no
  /// password set yet) — drives the Create Password flow.
  final bool hasPassword;

  final bool googleLinked;
  final bool appleLinked;
  final bool emailTwoFactorActive;
  final bool smsTwoFactorActive;

  /// A mock verification-code request is in flight (submit button spinner).
  final bool isRequestingCode;

  /// Security activity log, newest first.
  final List<SecurityActivity> activities;

  bool isProviderLinked(LinkedProvider provider) => switch (provider) {
    LinkedProvider.google => googleLinked,
    LinkedProvider.apple => appleLinked,
  };

  int get linkedProviderCount => (googleLinked ? 1 : 0) + (appleLinked ? 1 : 0);

  /// The account must always keep at least one way to sign in.
  bool get canUnlinkProvider => hasPassword || linkedProviderCount > 1;

  SecurityState copyWith({
    String? accountEmail,
    bool? hasPassword,
    bool? googleLinked,
    bool? appleLinked,
    bool? emailTwoFactorActive,
    bool? smsTwoFactorActive,
    bool? isRequestingCode,
    List<SecurityActivity>? activities,
  }) {
    return SecurityState(
      accountEmail: accountEmail ?? this.accountEmail,
      hasPassword: hasPassword ?? this.hasPassword,
      googleLinked: googleLinked ?? this.googleLinked,
      appleLinked: appleLinked ?? this.appleLinked,
      emailTwoFactorActive: emailTwoFactorActive ?? this.emailTwoFactorActive,
      smsTwoFactorActive: smsTwoFactorActive ?? this.smsTwoFactorActive,
      isRequestingCode: isRequestingCode ?? this.isRequestingCode,
      activities: activities ?? this.activities,
    );
  }
}

/// Debug-only sample account used to reproduce the Stitch frame
/// (email + 4 activity events, Google linked, email 2FA on).
const SecurityState _mockAccount = SecurityState(
  accountEmail: 'dineth.athlete@example.com',
  hasPassword: _kMockAccountHasPassword,
  googleLinked: true,
  appleLinked: false,
  emailTwoFactorActive: true,
  smsTwoFactorActive: false,
  activities: [
    SecurityActivity(
      id: 'sec_1',
      title: 'Password Changed',
      timestamp: 'Just now',
      deviceInfo: 'Password updated successfully with 2FA verification',
      location: 'Verified',
      statusBadge: 'Success',
      kind: SecurityActivityKind.passwordChange,
    ),
    SecurityActivity(
      id: 'sec_2',
      title: 'New Apple Device Login',
      timestamp: 'Today · 10:15 AM',
      deviceInfo: 'iPhone 15 Pro · Safari iOS 18',
      location: 'London, UK',
      statusBadge: 'Authorized',
      kind: SecurityActivityKind.deviceLogin,
      platform: 'iOS',
    ),
    SecurityActivity(
      id: 'sec_3',
      title: 'New Android Device Login',
      timestamp: 'Yesterday · 18:42',
      deviceInfo: 'Samsung Galaxy S24 Ultra · Mobile',
      location: 'Manchester, UK',
      statusBadge: 'Authorized',
      kind: SecurityActivityKind.deviceLogin,
      platform: 'Android',
    ),
    SecurityActivity(
      id: 'sec_4',
      title: 'Google Account Linked',
      timestamp: 'Oct 08 · 14:20',
      deviceInfo: 'dineth.athlete@example.com connected for sign-in',
      location: 'Active',
      statusBadge: 'Success',
      kind: SecurityActivityKind.providerLink,
    ),
  ],
);

/// In-memory mock backend for the Password & Security screen.
///
/// TODO(task2): replace every method with a call against the Firebase-backed
/// repository defined in `docs/backend-plan/` (password change with email
/// verification code, 2FA enrollment, provider link/unlink, activity log in
/// Firestore).
@riverpod
class SecurityNotifier extends _$SecurityNotifier {
  @override
  SecurityState build() =>
      kUseMockSecurityData ? _mockAccount : const SecurityState();

  /// Simulated network latency for every mock action.
  Future<void> _simulate([int milliseconds = 450]) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));

  SecurityActivity _event({
    required String title,
    required String deviceInfo,
    required String statusBadge,
    String location = '',
    required SecurityActivityKind kind,
    String? platform,
  }) {
    return SecurityActivity(
      id: 'sec_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      timestamp: 'Just now',
      deviceInfo: deviceInfo,
      location: location,
      statusBadge: statusBadge,
      kind: kind,
      platform: platform,
    );
  }

  /// "Forgot?" → sends a password reset link to [SecurityState.accountEmail].
  Future<void> sendPasswordResetLink() async {
    await _simulate(400);
  }

  /// Requests the 6-digit email confirmation code required before a password
  /// change/create and before SMS verification.
  Future<void> requestSecurityCode() async {
    state = state.copyWith(isRequestingCode: true);
    try {
      await _simulate();
    } finally {
      state = state.copyWith(isRequestingCode: false);
    }
  }

  /// Applies the password after the 6-digit code was verified.
  Future<void> completePasswordUpdate({required bool wasCreating}) async {
    await _simulate();
    state = state.copyWith(
      hasPassword: true,
      activities: [
        _event(
          title: wasCreating ? 'Password Created' : 'Password Changed',
          deviceInfo: wasCreating
              ? 'Password set for this account'
              : 'Password updated for this account',
          statusBadge: 'Success',
          kind: SecurityActivityKind.passwordChange,
        ),
        ...state.activities,
      ],
    );
  }

  /// Enables or disables a two-factor channel.
  Future<void> setTwoFactor({
    required TwoFactorChannel channel,
    required bool enabled,
  }) async {
    await _simulate();
    final String title = switch (channel) {
      TwoFactorChannel.email =>
        enabled
            ? 'Email authentication enabled'
            : 'Email authentication disabled',
      TwoFactorChannel.sms =>
        enabled ? 'SMS authentication enabled' : 'SMS authentication disabled',
    };
    state = state.copyWith(
      emailTwoFactorActive: channel == TwoFactorChannel.email
          ? enabled
          : state.emailTwoFactorActive,
      smsTwoFactorActive: channel == TwoFactorChannel.sms
          ? enabled
          : state.smsTwoFactorActive,
      activities: [
        _event(
          title: title,
          deviceInfo: 'Two-factor authentication updated',
          statusBadge: 'Security update',
          kind: SecurityActivityKind.twoFactor,
        ),
        ...state.activities,
      ],
    );
  }

  /// Links a Google/Apple account to this sign-in.
  Future<void> connectProvider(LinkedProvider provider) async {
    await _simulate();
    state = state.copyWith(
      googleLinked: provider == LinkedProvider.google
          ? true
          : state.googleLinked,
      appleLinked: provider == LinkedProvider.apple ? true : state.appleLinked,
      activities: [
        _event(
          title: '${provider.label} Account Linked',
          deviceInfo: state.accountEmail.isEmpty
              ? 'Connected for sign-in'
              : '${state.accountEmail} connected for sign-in',
          statusBadge: 'Success',
          location: 'Active',
          kind: SecurityActivityKind.providerLink,
        ),
        ...state.activities,
      ],
    );
  }

  /// Unlinks a Google/Apple account. Callers must guard
  /// [SecurityState.canUnlinkProvider] first — an account always keeps at
  /// least one sign-in method.
  Future<void> disconnectProvider(LinkedProvider provider) async {
    await _simulate();
    state = state.copyWith(
      googleLinked: provider == LinkedProvider.google
          ? false
          : state.googleLinked,
      appleLinked: provider == LinkedProvider.apple ? false : state.appleLinked,
      activities: [
        _event(
          title: '${provider.label} Account Unlinked',
          deviceInfo: 'Sign-in with ${provider.label} removed',
          statusBadge: 'Success',
          location: 'Removed',
          kind: SecurityActivityKind.providerLink,
        ),
        ...state.activities,
      ],
    );
  }
}
