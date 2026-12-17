import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';

enum OrderDetailsStatus { loading, loaded, failure }

class OrderDetailsState extends Equatable {
  const OrderDetailsState({
    this.status = OrderDetailsStatus.loading,
    this.details,
    this.failure,
    this.isUpdating = false,
    this.actionFailure,
    this.lastAppliedStatus,
  });

  final OrderDetailsStatus status;
  final AdminOrderDetails? details;
  final Failure? failure;

  /// A status change RPC is in flight; action buttons disable.
  final bool isUpdating;

  /// One-shot failure from the last status change, for a snackbar.
  /// Cleared when the next action starts.
  final Failure? actionFailure;

  /// One-shot success from the last status change, for a snackbar.
  final OrderStatus? lastAppliedStatus;

  OrderDetailsState copyWith({
    OrderDetailsStatus? status,
    AdminOrderDetails? details,
    Failure? failure,
    bool clearFailure = false,
    bool? isUpdating,
    Failure? actionFailure,
    bool clearActionFailure = false,
    OrderStatus? lastAppliedStatus,
    bool clearLastAppliedStatus = false,
  }) {
    return OrderDetailsState(
      status: status ?? this.status,
      details: details ?? this.details,
      failure: clearFailure ? null : (failure ?? this.failure),
      isUpdating: isUpdating ?? this.isUpdating,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      lastAppliedStatus: clearLastAppliedStatus
          ? null
          : (lastAppliedStatus ?? this.lastAppliedStatus),
    );
  }

  @override
  List<Object?> get props => [
    status,
    details,
    failure,
    isUpdating,
    actionFailure,
    lastAppliedStatus,
  ];
}
