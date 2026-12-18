/// Shared numeric-input parsing for admin forms.
///
/// Accepts Western and Arabic-Indic digits and a comma decimal
/// separator, since the admin may type either. Returns null for
/// empty or unparseable text; each form decides whether empty is
/// allowed.
double? parseAmountInput(String text) {
  final normalized = text
      .trim()
      .replaceAll(',', '.')
      .replaceAllMapped(
        RegExp(r'[٠-٩]'),
        (match) => '${match.group(0)!.codeUnitAt(0) - 0x660}',
      );
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}

/// Whole-number variant of [parseAmountInput] (usage limits,
/// delivery days). A decimal point makes it invalid, not rounded.
int? parseCountInput(String text) {
  final normalized = text.trim().replaceAllMapped(
    RegExp(r'[٠-٩]'),
    (match) => '${match.group(0)!.codeUnitAt(0) - 0x660}',
  );
  if (normalized.isEmpty) return null;
  return int.tryParse(normalized);
}
