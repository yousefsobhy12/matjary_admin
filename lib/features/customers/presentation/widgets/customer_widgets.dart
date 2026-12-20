import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';

/// Localized message for a customers failure; unexpected failures
/// keep their detail (truncated) so a screenshot is diagnosable
/// as-is -- hiding it cost two diagnosis rounds in S4.
String customersFailureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    NotConfiguredFailure() => l10n.notConfiguredError,
    NotAdminFailure() => l10n.notAdminError,
    CustomerNotFoundFailure() => l10n.customerNotFound,
    UnexpectedFailure(:final message) =>
      message == null || message.isEmpty
          ? l10n.genericError
          : l10n.unexpectedErrorDetail(
              message.length > 220 ? '${message.substring(0, 220)}…' : message,
            ),
    _ => l10n.genericError,
  };
}

String formatCustomerDate(BuildContext context, DateTime dateTime) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(locale).format(dateTime);
}

String customerDisplayName(AppLocalizations l10n, AdminCustomer customer) =>
    customer.name ?? l10n.unnamedCustomer;

/// Indigo-tinted initials avatar, or the profile photo when the
/// customer set one. A broken photo URL falls back to initials.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({super.key, required this.customer, this.radius = 22});

  final AdminCustomer customer;
  final double radius;

  String get _initials {
    final name = customer.name?.trim() ?? '';
    if (name.isEmpty) return '?';
    final parts = name.split(RegExp(r'\s+'));
    final first = parts.first.characters.first;
    final second = parts.length > 1 ? parts[1].characters.first : '';
    return '$first$second'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = customer.avatarUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primary.withValues(alpha: 0.14),
      foregroundImage: url == null ? null : NetworkImage(url),
      onForegroundImageError: url == null ? null : (_, _) {},
      child: Text(
        _initials,
        style: TextStyle(
          color: colors.primary,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.72,
        ),
      ),
    );
  }
}

/// Phone number, always left-to-right so the digits read correctly
/// inside Arabic text.
class CustomerPhoneText extends StatelessWidget {
  const CustomerPhoneText({super.key, required this.customer, this.style});

  final AdminCustomer customer;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final phone = customer.phone;
    return Text(
      phone ?? l10n.phoneNotAdded,
      textDirection: phone == null ? null : TextDirection.ltr,
      style:
          style ??
          Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
    );
  }
}
