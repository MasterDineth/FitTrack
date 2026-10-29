/// Pure password strength rules for the Change/Create Password form.
///
/// Kept free of Flutter imports so the rules can be unit tested directly.
/// The same four rules drive the live checklist in the strength meter and the
/// submit validation in `change_password_card.dart`.
class PasswordRules {
  const PasswordRules(this.value);

  /// The raw new-password string currently typed into the form.
  final String value;

  /// Rule 1: at least 8 characters.
  bool get hasMinLength => value.length >= 8;

  /// Rule 2: at least one digit (0–9).
  bool get hasNumber => RegExp(r'[0-9]').hasMatch(value);

  /// Rule 3: upper and lowercase letters.
  bool get hasUpperAndLower =>
      RegExp(r'[a-z]').hasMatch(value) && RegExp(r'[A-Z]').hasMatch(value);

  /// Rule 4: at least one special symbol (!#$ and friends).
  bool get hasSymbol => RegExp(r'[^A-Za-z0-9]').hasMatch(value);

  /// Score from 0 to 4 — one point per satisfied rule.
  int get score =>
      (hasMinLength ? 1 : 0) +
      (hasNumber ? 1 : 0) +
      (hasUpperAndLower ? 1 : 0) +
      (hasSymbol ? 1 : 0);

  /// `true` when every rule passes — the minimum to submit the form.
  bool get isStrong => score == 4;

  /// Strength label shown next to the segmented bar.
  String get label {
    if (value.isEmpty) return 'Enter Password';
    return switch (score) {
      2 => 'Fair',
      3 => 'Strong',
      4 => 'Very Strong',
      // Scores 0–1 satisfy almost nothing: never label these "Very Strong".
      _ => 'Weak',
    };
  }

  /// Whether the confirmation field matches the new password.
  bool matchesConfirmation(String confirmation) =>
      value.isNotEmpty && value == confirmation;
}
