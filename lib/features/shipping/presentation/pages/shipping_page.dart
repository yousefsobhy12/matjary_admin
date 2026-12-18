import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';
import 'package:matjary_admin/features/products/presentation/widgets/product_widgets.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/shipping_form_validation.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_state.dart';
import 'package:matjary_admin/features/shipping/presentation/widgets/shipping_widgets.dart';

/// Shipping rates list: the 27 governorates cheapest first,
/// search by Arabic/English name, edit fee + delivery window +
/// active in a dialog. Deactivating a governorate stops customers
/// ordering to it, and the dialog says so plainly.
class ShippingPage extends StatefulWidget {
  const ShippingPage({super.key});

  @override
  State<ShippingPage> createState() => _ShippingPageState();
}

class _ShippingPageState extends State<ShippingPage> {
  int _lastAnnouncedAction = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocConsumer<ShippingCubit, ShippingState>(
        listenWhen: (previous, current) =>
            current.actionCounter != previous.actionCounter,
        listener: (context, state) {
          if (state.actionCounter == _lastAnnouncedAction) return;
          _lastAnnouncedAction = state.actionCounter;
          final saved = state.rates.where(
            (rate) => rate.governorateCode == state.lastSavedGovernorate,
          );
          if (saved.isEmpty) return;
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                l10n.shippingRateSavedFor(saved.first.nameFor(languageCode)),
              ),
            ),
          );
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
                                l10n.shipping,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.shippingSubtitle,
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
                              : () => context.read<ShippingCubit>().load(),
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
                      ],
                    ),
                    const SizedBox(height: 24),
                    switch (state.status) {
                      ShippingStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      ShippingStatus.failure => _ShippingError(state: state),
                      ShippingStatus.loaded => _ShippingContent(state: state),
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
}

class _ShippingError extends StatelessWidget {
  const _ShippingError({required this.state});

  final ShippingState state;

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
                  ? l10n.shippingLoadError
                  : shippingFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<ShippingCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShippingContent extends StatelessWidget {
  const _ShippingContent({required this.state});

  final ShippingState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final visible = state.visibleRates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) => context.read<ShippingCubit>().setQuery(value),
          decoration: InputDecoration(
            hintText: l10n.searchShippingHint,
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
        if (visible.isEmpty)
          Text(
            l10n.noShippingMatch,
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
                    key: ValueKey(visible[i].governorateCode),
                    index: i,
                    child: _ShippingRow(
                      rate: visible[i],
                      busy:
                          state.busyGovernorateCode ==
                          visible[i].governorateCode,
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

class _ShippingRow extends StatelessWidget {
  const _ShippingRow({required this.rate, required this.busy});

  final AdminShippingRate rate;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                rate.nameFor(languageCode),
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (!rate.isActive) ...[
              const SizedBox(width: 10),
              ProductBadge(
                label: l10n.promoStatusInactive,
                background: colors.error,
                foreground: colors.onError,
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${rate.governorateCode} · ${deliveryWindowLabel(l10n, rate)}',
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
      ],
    );

    final feeBlock = Text(
      formatMoney(context, rate.fee),
      style: textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: colors.textPrimary,
      ),
    );

    return InkWell(
      onTap: busy ? null : () => _openEditor(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final editButton = IconButton(
              tooltip: l10n.edit,
              onPressed: busy ? null : () => _openEditor(context),
              icon: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.edit_outlined),
            );
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  identity,
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: feeBlock),
                      editButton,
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
                    child: feeBlock,
                  ),
                ),
                const SizedBox(width: 8),
                editButton,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final cubit = context.read<ShippingCubit>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _ShippingEditorDialog(cubit: cubit, rate: rate),
    );
  }
}

/// Edit one governorate's fee/window/active. Save failures stay
/// inline and the dialog stays open.
class _ShippingEditorDialog extends StatefulWidget {
  const _ShippingEditorDialog({required this.cubit, required this.rate});

  final ShippingCubit cubit;
  final AdminShippingRate rate;

  @override
  State<_ShippingEditorDialog> createState() => _ShippingEditorDialogState();
}

class _ShippingEditorDialogState extends State<_ShippingEditorDialog> {
  late final _fee = TextEditingController(text: _amountText(widget.rate.fee));
  late final _minDays = TextEditingController(
    text: '${widget.rate.minDeliveryDays}',
  );
  late final _maxDays = TextEditingController(
    text: '${widget.rate.maxDeliveryDays}',
  );
  late bool _isActive = widget.rate.isActive;
  bool _showErrors = false;
  bool _saving = false;
  Failure? _saveFailure;

  static String _amountText(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  @override
  void dispose() {
    for (final controller in [_fee, _minDays, _maxDays]) {
      controller.dispose();
    }
    super.dispose();
  }

  ShippingFormValues get _values => ShippingFormValues(
    feeText: _fee.text,
    minDaysText: _minDays.text,
    maxDaysText: _maxDays.text,
  );

  Future<void> _submit() async {
    final values = _values;
    final errors = validateShippingForm(values);
    setState(() {
      _showErrors = true;
      _saveFailure = null;
    });
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    final failure = await widget.cubit.saveShippingRate(
      widget.rate,
      values.toDraft(isActive: _isActive),
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _saveFailure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final languageCode = Localizations.localeOf(context).languageCode;
    final errors = _showErrors
        ? validateShippingForm(_values)
        : const <ShippingFormError>[];

    String? errorFor(ShippingFormError error, String message) =>
        errors.contains(error) ? message : null;

    return AlertDialog(
      title: Text(
        '${l10n.editShippingRate} — ${widget.rate.nameFor(languageCode)}',
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _fee,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.shippingFeeEgp,
                  errorText:
                      errorFor(
                        ShippingFormError.feeInvalid,
                        l10n.invalidNumber,
                      ) ??
                      errorFor(ShippingFormError.feeNegative, l10n.feeNegative),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minDays,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.minDeliveryDays,
                        errorText:
                            errorFor(
                              ShippingFormError.minDaysInvalid,
                              l10n.invalidNumber,
                            ) ??
                            errorFor(
                              ShippingFormError.minDaysNegative,
                              l10n.deliveryDaysNegative,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _maxDays,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.maxDeliveryDays,
                        errorText:
                            errorFor(
                              ShippingFormError.maxDaysInvalid,
                              l10n.invalidNumber,
                            ) ??
                            errorFor(
                              ShippingFormError.maxDaysNegative,
                              l10n.deliveryDaysNegative,
                            ) ??
                            errorFor(
                              ShippingFormError.maxDaysBeforeMinDays,
                              l10n.maxDaysBeforeMinDays,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.shippingRateActive),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              if (!_isActive)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 20, color: colors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.shippingInactiveWarning,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.textSecondary),
                      ),
                    ),
                  ],
                ),
              if (_saveFailure != null) ...[
                const SizedBox(height: 8),
                Text(
                  shippingFailureMessage(l10n, _saveFailure),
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
              : Text(l10n.saveShippingRate),
        ),
      ],
    );
  }
}
