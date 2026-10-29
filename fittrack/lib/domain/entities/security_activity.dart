import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_activity.freezed.dart';
part 'security_activity.g.dart';

/// Category of a security log entry — drives the row icon and accent tone in
/// the Password & Security activity log.
enum SecurityActivityKind {
  /// A password was changed or created.
  passwordChange,

  /// A sign-in from a device ([SecurityActivity.platform] says which one).
  deviceLogin,

  /// A third-party provider (Google / Apple) was linked or unlinked.
  providerLink,

  /// Two-factor authentication was enabled, disabled or verified.
  twoFactor,
}

@freezed
abstract class SecurityActivity with _$SecurityActivity {
  const SecurityActivity._();

  const factory SecurityActivity({
    required String id,
    required String title,

    /// Display timestamp, already formatted for the log row
    /// (for example `Just now`, `Today · 10:15 AM`, `Oct 08 · 14:20`).
    required String timestamp,

    /// Supporting line: device/browser or a short description.
    required String deviceInfo,

    /// Optional trailing detail (for example `London, UK`). Empty when unknown.
    required String location,

    /// Short status word shown inside the badge (`Success`, `Authorized`).
    required String statusBadge,

    /// Category used for the icon and accent tone.
    @Default(SecurityActivityKind.passwordChange) SecurityActivityKind kind,

    /// `iOS` / `Android` for [SecurityActivityKind.deviceLogin] — chooses the
    /// device icon and badge tone.
    String? platform,
  }) = _SecurityActivity;

  factory SecurityActivity.fromJson(Map<String, dynamic> json) =>
      _$SecurityActivityFromJson(json);
}
