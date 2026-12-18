import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/promo_form_validation.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_state.dart';
import 'package:matjary_admin/features/offers/presentation/widgets/offer_widgets.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';
import 'package:matjary_admin/features/products/presentation/widgets/product_widgets.dart';

/// Promo codes list: search by code, active/inactive filter
/// chips, add/edit in a dialog (the form is small, like the
/// variant editor in products), activate/deactivate and delete on
/// the row. A used code's delete is refused by the server and the
/// snackbar says to deactivate instead.
class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  int _lastAnnouncedAction = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocConsumer<OffersCubit, OffersState>(
        listenWhen: (previous, current) =>
            current.actionCounter != previous.actionCounter,
        listener: (context, state) {
          if (state.actionCounter == _lastAnnouncedAction) return;
          _lastAnnouncedAction = state.actionCounter;
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          if (state.actionFailure != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(offersFailureMessage(l10n, state.actionFailure)),
                backgroundColor: colors.error,
              ),
            );
          } else if (state.lastAction != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(switch (state.lastAction!) {
                  OffersAction.created => l10n.promoCreated,
                  OffersAction.updated => l10n.promoUpdated,
                  OffersAction.activated => l10n.promoActivated,
                  OffersAction.deactivated => l10n.promoDeactivated,
                  OffersAction.deleted => l10n.promoDeleted,
                }),
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.offers,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.offersSubtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.refresh,
                          onPressed: state.isRefreshing
                              ? null
                              : () => context.read<OffersCubit>().load(),
                          icon: state.isRefreshing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: state.status == OffersStatus.loaded
                              ? () => _openEditor(context, state, null)
                              : null,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addPromoCode),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    switch (state.status) {
                      OffersStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      OffersStatus.failure => _OffersError(state: state),
                      OffersStatus.loaded => _OffersContent(
                        state: state,
                        onEdit: (code) => _openEditor(context, state, code),
                      ),
                    },
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    OffersState state,
    AdminPromoCode? code,
  ) async {
    final cubit = context.read<OffersCubit>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _PromoEditorDialog(
        cubit: cubit,
        code: code,
        existingCodes: [for (final item in state.codes) item.code],
      ),
    );
  }
}

class _OffersError extends StatelessWidget {
  const _OffersError({required this.state});

  final OffersState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
            const SizedBox(height: 16),
            Text(
              state.failure == null
                  ? l10n.offersLoadError
                  : offersFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<OffersCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _OffersContent extends StatelessWidget {
  const _OffersContent({required this.state, required this.onEdit});

  final OffersState state;
  final void Function(AdminPromoCode code) onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final visible = state.visibleCodes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) => context.read<OffersCubit>().setQuery(value),
          decoration: InputDecoration(
            hintText: l10n.searchPromoCodesHint,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.surfaceMuted),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.surfaceMuted),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ProductFilterChip(
              label:
                  '${l10n.allPromoCodes} '
                  '(${state.countFor(PromoStatusFilter.all)})',
              selected: state.statusFilter == PromoStatusFilter.all,
              onSelected: () => context.read<OffersCubit>().setStatusFilter(
                PromoStatusFilter.all,
              ),
            ),
            ProductFilterChip(
              label:
                  '${l10n.activePromoCodes} '
                  '(${state.countFor(PromoStatusFilter.active)})',
              selected: state.statusFilter == PromoStatusFilter.active,
              onSelected: () => context.read<OffersCubit>().setStatusFilter(
                PromoStatusFilter.active,
              ),
            ),
            ProductFilterChip(
              label:
                  '${l10n.inactivePromoCodes} '
                  '(${state.countFor(PromoStatusFilter.inactive)})',
              selected: state.statusFilter == PromoStatusFilter.inactive,
              onSelected: () => context.read<OffersCubit>().setStatusFilter(
                PromoStatusFilter.inactive,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          Text(
            state.codes.isEmpty ? l10n.noPromoCodesYet : l10n.noPromoCodesMatch,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.surfaceMuted),
            ),
            child: Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
                  ProductFadeSlideIn(
                    key: ValueKey(visible[i].id),
                    index: i,
                    child: _PromoRow(
                      code: visible[i],
                      busy: state.busyCodeId == visible[i].id,
                      onEdit: () => onEdit(visible[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _PromoRow extends StatelessWidget {
  const _PromoRow({
    required this.code,
    required this.busy,
    required this.onEdit,
  });

  final AdminPromoCode code;
  final bool busy;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final status = code.statusAt(DateTime.now());
    final (badgeBackground, badgeForeground) = switch (status) {
      PromoCodeStatus.active => (colors.primary, colors.onPrimary),
      PromoCodeStatus.inactive => (colors.surfaceMuted, colors.textSecondary),
      PromoCodeStatus.notStarted => (colors.accent, colors.onAccent),
      PromoCodeStatus.expired => (colors.error, colors.onError),
      PromoCodeStatus.exhausted => (colors.error, colors.onError),
    };

    final details = <String>[
      if (code.minOrderAmount > 0)
        l10n.minOrderShort(formatMoney(context, code.minOrderAmount)),
      if (code.maxDiscountAmount != null)
        l10n.maxDiscountShort(formatMoney(context, code.maxDiscountAmount!)),
      if (code.usageLimit != null)
        l10n.promoUsageLimited(code.usedCount, code.usageLimit!)
      else
        l10n.promoUsageUnlimited(code.usedCount),
      if (code.startsAt != null)
        l10n.validFrom(formatPromoDate(context, code.startsAt!)),
      if (code.expiresAt != null)
        l10n.validUntil(formatPromoDate(context, code.expiresAt!)),
    ];

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                code.code,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ProductBadge(
              label: promoStatusLabel(l10n, status),
              background: badgeBackground,
              foreground: badgeForeground,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          details.join(' · '),
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
      ],
    );

    final discountBlock = Text(
      promoDiscountLabel(context, code),
      style: textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: colors.textAccent,
      ),
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.edit,
          onPressed: busy ? null : onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: code.isActive ? l10n.deactivate : l10n.activate,
          onPressed: busy
              ? null
              : () => context.read<OffersCubit>().toggleActive(code),
          icon: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  code.isActive
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
        ),
        IconButton(
          tooltip: l10n.deletePromoCode,
          onPressed: busy ? null : () => _confirmDelete(context),
          icon: Icon(Icons.delete_outline, color: colors.error),
        ),
      ],
    );

    return InkWell(
      onTap: busy ? null : onEdit,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  identity,
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: discountBlock),
                      actions,
                    ],
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 3, child: identity),
                const SizedBox(width: 16),
                SizedBox(
                  width: 170,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: discountBlock,
                  ),
                ),
                const SizedBox(width: 8),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final cubit = context.read<OffersCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deletePromoTitle),
        content: Text(l10n.deletePromoBody(code.code)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepPromoCode),
          ),
          // Danger action stays outlined with a red border, same
          // radius/height as the confirm buttons (S3 language).
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: colors.error, width: 1.5),
            ),
            child: Text(l10n.confirmDeletePromo),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deletePromoCode(code);
    }
  }
}

/// Add/edit promo code. A dialog, not a page: the form is one
/// screen of fields with no sub-resources, like the variant
/// editor. Save failures stay inline and the dialog stays open.
class _PromoEditorDialog extends StatefulWidget {
  const _PromoEditorDialog({
    required this.cubit,
    required this.code,
    required this.existingCodes,
  });

  final OffersCubit cubit;

  /// Null when adding.
  final AdminPromoCode? code;

  /// Stored codes, for the instant duplicate check (the server
  /// unique constraint still guards races).
  final List<String> existingCodes;

  @override
  State<_PromoEditorDialog> createState() => _PromoEditorDialogState();
}

class _PromoEditorDialogState extends State<_PromoEditorDialog> {
  late final _code = TextEditingController(text: widget.code?.code ?? '');
  late DiscountType _discountType =
      widget.code?.discountType ?? DiscountType.percent;
  late final _discountValue = TextEditingController(
    text: widget.code == null ? '' : _amountText(widget.code!.discountValue),
  );
  late final _minOrder = TextEditingController(
    text: widget.code == null || widget.code!.minOrderAmount == 0
        ? ''
        : _amountText(widget.code!.minOrderAmount),
  );
  late final _maxDiscount = TextEditingController(
    text: widget.code?.maxDiscountAmount == null
        ? ''
        : _amountText(widget.code!.maxDiscountAmount!),
  );
  late final _usageLimit = TextEditingController(
    text: widget.code?.usageLimit?.toString() ?? '',
  );
  late DateTime? _startsAt = widget.code?.startsAt;
  late DateTime? _expiresAt = widget.code?.expiresAt;
  late bool _isActive = widget.code?.isActive ?? true;
  bool _showErrors = false;
  bool _saving = false;
  Failure? _saveFailure;
  bool _duplicateCode = false;

  static String _amountText(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  @override
  void dispose() {
    for (final controller in [
      _code,
      _discountValue,
      _minOrder,
      _maxDiscount,
      _usageLimit,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  PromoFormValues get _values => PromoFormValues(
    codeText: _code.text,
    discountType: _discountType,
    discountValueText: _discountValue.text,
    minOrderText: _minOrder.text,
    maxDiscountText: _maxDiscount.text,
    usageLimitText: _usageLimit.text,
    startsAt: _startsAt,
    expiresAt: _expiresAt,
  );

  Future<void> _submit() async {
    final values = _values;
    final errors = validatePromoForm(values);
    final duplicate =
        errors.isEmpty &&
        values.code != widget.code?.code &&
        widget.existingCodes.contains(values.code);
    setState(() {
      _showErrors = true;
      _duplicateCode = duplicate;
      _saveFailure = null;
    });
    if (errors.isNotEmpty || duplicate) return;
    setState(() => _saving = true);
    final failure = await widget.cubit.savePromoCode(
      widget.code?.id,
      values.toDraft(isActive: _isActive),
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _saveFailure = failure;
        _duplicateCode = failure is DuplicatePromoCodeFailure;
      });
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startsAt : _expiresAt;
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? (isStart
                ? const TimeOfDay(hour: 0, minute: 0)
                : const TimeOfDay(hour: 23, minute: 59))
          : TimeOfDay.fromDateTime(current),
    );
    if (!mounted) return;
    // Cancelling the time step keeps the picked date with the
    // sensible edge-of-day default instead of dropping it.
    final effective =
        time ??
        (isStart
            ? const TimeOfDay(hour: 0, minute: 0)
            : const TimeOfDay(hour: 23, minute: 59));
    setState(() {
      final picked = DateTime(
        date.year,
        date.month,
        date.day,
        effective.hour,
        effective.minute,
      );
      if (isStart) {
        _startsAt = picked;
      } else {
        _expiresAt = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final errors = _showErrors
        ? validatePromoForm(_values)
        : const <PromoFormError>[];

    String? errorFor(PromoFormError error, String message) =>
        errors.contains(error) ? message : null;

    return AlertDialog(
      title: Text(widget.code == null ? l10n.addPromoCode : l10n.editPromoCode),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.promoCode,
                  hintText: l10n.promoCodeHint,
                  errorText:
                      errorFor(
                        PromoFormError.codeRequired,
                        l10n.promoCodeRequired,
                      ) ??
                      errorFor(
                        PromoFormError.codeInvalid,
                        l10n.promoCodeInvalid,
                      ) ??
                      (_duplicateCode ? l10n.duplicatePromoCodeError : null),
                ),
                onChanged: (_) => setState(() => _duplicateCode = false),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.discountType,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ProductFilterChip(
                    label: l10n.discountPercent,
                    selected: _discountType == DiscountType.percent,
                    onSelected: () =>
                        setState(() => _discountType = DiscountType.percent),
                  ),
                  ProductFilterChip(
                    label: l10n.discountFixed,
                    selected: _discountType == DiscountType.fixed,
                    onSelected: () =>
                        setState(() => _discountType = DiscountType.fixed),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _discountValue,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.discountValue,
                  suffixText: _discountType == DiscountType.percent
                      ? '%'
                      : l10n.currencyEgp,
                  errorText:
                      errorFor(
                        PromoFormError.discountValueInvalid,
                        l10n.invalidNumber,
                      ) ??
                      errorFor(
                        PromoFormError.percentOutOfRange,
                        l10n.percentOutOfRange,
                      ) ??
                      errorFor(
                        PromoFormError.fixedNotPositive,
                        l10n.fixedDiscountNotPositive,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _minOrder,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.minOrderAmount,
                  helperText: l10n.minOrderHint,
                  errorText:
                      errorFor(
                        PromoFormError.minOrderInvalid,
                        l10n.invalidNumber,
                      ) ??
                      errorFor(
                        PromoFormError.minOrderNegative,
                        l10n.minOrderNegative,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _maxDiscount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.maxDiscountAmount,
                  helperText: l10n.maxDiscountHint,
                  errorText:
                      errorFor(
                        PromoFormError.maxDiscountInvalid,
                        l10n.invalidNumber,
                      ) ??
                      errorFor(
                        PromoFormError.maxDiscountNotPositive,
                        l10n.maxDiscountNotPositive,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _usageLimit,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.usageLimit,
                  helperText: l10n.usageLimitHint,
                  errorText:
                      errorFor(
                        PromoFormError.usageLimitInvalid,
                        l10n.invalidNumber,
                      ) ??
                      errorFor(
                        PromoFormError.usageLimitNotPositive,
                        l10n.usageLimitNotPositive,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              _DateField(
                label: l10n.startsAt,
                value: _startsAt,
                onPick: () => _pickDate(isStart: true),
                onClear: () => setState(() => _startsAt = null),
              ),
              const SizedBox(height: 16),
              _DateField(
                label: l10n.expiresAt,
                value: _expiresAt,
                onPick: () => _pickDate(isStart: false),
                onClear: () => setState(() => _expiresAt = null),
                errorText: errorFor(
                  PromoFormError.expiresNotAfterStarts,
                  l10n.expiresNotAfterStarts,
                ),
              ),
              if (widget.code != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.code!.usageLimit != null
                      ? l10n.promoUsageLimited(
                          widget.code!.usedCount,
                          widget.code!.usageLimit!,
                        )
                      : l10n.promoUsageUnlimited(widget.code!.usedCount),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textSecondary),
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.promoCodeActive),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              if (_saveFailure != null && !_duplicateCode) ...[
                const SizedBox(height: 8),
                Text(
                  offersFailureMessage(l10n, _saveFailure),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.savePromoCode),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPick,
    required this.onClear,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              errorText: errorText,
              suffixIcon: value == null
                  ? const Icon(Icons.calendar_month_outlined)
                  : IconButton(
                      tooltip: l10n.clearDate,
                      onPressed: onClear,
                      icon: const Icon(Icons.clear),
                    ),
            ),
            child: Text(
              value == null
                  ? l10n.dateNotSet
                  : formatPromoDate(context, value!),
              style: TextStyle(
                color: value == null
                    ? colors.textSecondary
                    : colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
