import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

enum ShippingStatus { loading, loaded, failure }

class ShippingState extends Equatable {
  const ShippingState({
    this.status = ShippingStatus.loading,
    this.rates = const [],
    this.query = '',
    this.failure,
    this.lastSavedGovernorate,
    this.actionCounter = 0,
    this.isRefreshing = false,
    this.busyGovernorateCode,
  });

  final ShippingStatus status;

  /// Every governorate, cheapest first. Search runs client-side
  /// over the fixed 27 rows.
  final List<AdminShippingRate> rates;
  final String query;
  final Failure? failure;

  /// Governorate of the last successful edit, for the snackbar.
  /// Save failures are returned to the editor dialog instead, so
  /// it can stay open with the message inline.
  final String? lastSavedGovernorate;

  /// Bumped on every save so saving the same governorate twice
  /// still announces.
  final int actionCounter;
  final bool isRefreshing;

  /// Governorate with a save in flight.
  final String? busyGovernorateCode;

  List<AdminShippingRate> get visibleRates => [
    for (final rate in rates)
      if (rate.matchesQuery(query)) rate,
  ];

  ShippingState copyWith({
    ShippingStatus? status,
    List<AdminShippingRate>? rates,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    String? lastSavedGovernorate,
    int? actionCounter,
    bool? isRefreshing,
    String? busyGovernorateCode,
    bool clearBusyGovernorateCode = false,
  }) {
    return ShippingState(
      status: status ?? this.status,
      rates: rates ?? this.rates,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastSavedGovernorate: lastSavedGovernorate ?? this.lastSavedGovernorate,
      actionCounter: actionCounter ?? this.actionCounter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      busyGovernorateCode: clearBusyGovernorateCode
          ? null
          : (busyGovernorateCode ?? this.busyGovernorateCode),
    );
  }

  @override
  List<Object?> get props => [
    status,
    rates,
    query,
    failure,
    lastSavedGovernorate,
    actionCounter,
    isRefreshing,
    busyGovernorateCode,
  ];
}
