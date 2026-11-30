// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// In-memory mock backend for the Password & Security screen.
///
/// TODO(task2): replace every method with a call against the Firebase-backed
/// repository defined in `docs/backend-plan/` (password change with email
/// verification code, 2FA enrollment, provider link/unlink, activity log in
/// Firestore).

@ProviderFor(SecurityNotifier)
final securityProvider = SecurityNotifierProvider._();

/// In-memory mock backend for the Password & Security screen.
///
/// TODO(task2): replace every method with a call against the Firebase-backed
/// repository defined in `docs/backend-plan/` (password change with email
/// verification code, 2FA enrollment, provider link/unlink, activity log in
/// Firestore).
final class SecurityNotifierProvider
    extends $NotifierProvider<SecurityNotifier, SecurityState> {
  /// In-memory mock backend for the Password & Security screen.
  ///
  /// TODO(task2): replace every method with a call against the Firebase-backed
  /// repository defined in `docs/backend-plan/` (password change with email
  /// verification code, 2FA enrollment, provider link/unlink, activity log in
  /// Firestore).
  SecurityNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'securityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$securityNotifierHash();

  @$internal
  @override
  SecurityNotifier create() => SecurityNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecurityState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecurityState>(value),
    );
  }
}

String _$securityNotifierHash() => r'c5292b06ef41b4336f6ccff39e6ecca680e6d103';

/// In-memory mock backend for the Password & Security screen.
///
/// TODO(task2): replace every method with a call against the Firebase-backed
/// repository defined in `docs/backend-plan/` (password change with email
/// verification code, 2FA enrollment, provider link/unlink, activity log in
/// Firestore).

abstract class _$SecurityNotifier extends $Notifier<SecurityState> {
  SecurityState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SecurityState, SecurityState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SecurityState, SecurityState>,
              SecurityState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
