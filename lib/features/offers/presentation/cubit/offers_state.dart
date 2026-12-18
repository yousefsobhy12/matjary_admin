import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';

enum OffersStatus { loading, loaded, failure }

/// One-off outcomes the list page announces with a snackbar.
enum OffersAction { created, updated, activated, deactivated, deleted }

class OffersState extends Equatable {
  const OffersState({
    this.status = OffersStatus.loading,
    this.codes = const [],
    this.statusFilter = PromoStatusFilter.all,
    this.query = '',
    this.failure,
    this.actionFailure,
    this.lastAction,
    this.actionCounter = 0,
    this.isRefreshing = false,
    this.busyCodeId,
  });

  final OffersStatus status;

  /// Every code, newest first. Search/filter run client-side:
  /// the table holds a handful of rows by nature.
  final List<AdminPromoCode> codes;
  final PromoStatusFilter statusFilter;
  final String query;
  final Failure? failure;

  /// Failure of the last toggle/delete, shown as a snackbar.
  /// Save failures are returned to the editor dialog instead, so
  /// it can stay open with the message inline.
  final Failure? actionFailure;
  final OffersAction? lastAction;

  /// Bumped on every action outcome so identical consecutive
  /// outcomes still announce.
  final int actionCounter;
  final bool isRefreshing;

  /// Code with a toggle/delete/save in flight.
  final String? busyCodeId;

  List<AdminPromoCode> get visibleCodes {
    final term = query.trim().toUpperCase();
    return [
      for (final code in codes)
        if ((statusFilter == PromoStatusFilter.all ||
                (statusFilter == PromoStatusFilter.active) == code.isActive) &&
            (term.isEmpty || code.code.contains(term)))
          code,
    ];
  }

  int countFor(PromoStatusFilter filter) => switch (filter) {
    PromoStatusFilter.all => codes.length,
    PromoStatusFilter.active => codes.where((code) => code.isActive).length,
    PromoStatusFilter.inactive => codes.where((code) => !code.isActive).length,
  };

  OffersState copyWith({
    OffersStatus? status,
    List<AdminPromoCode>? codes,
    PromoStatusFilter? statusFilter,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    OffersAction? lastAction,
    bool clearLastAction = false,
    int? actionCounter,
    bool? isRefreshing,
    String? busyCodeId,
    bool clearBusyCodeId = false,
  }) {
    return OffersState(
      status: status ?? this.status,
      codes: codes ?? this.codes,
      statusFilter: statusFilter ?? this.statusFilter,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      lastAction: clearLastAction ? null : (lastAction ?? this.lastAction),
      actionCounter: actionCounter ?? this.actionCounter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      busyCodeId: clearBusyCodeId ? null : (busyCodeId ?? this.busyCodeId),
    );
  }

  @override
  List<Object?> get props => [
    status,
    codes,
    statusFilter,
    query,
    failure,
    actionFailure,
    lastAction,
    actionCounter,
    isRefreshing,
    busyCodeId,
  ];
}
