import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';

enum CustomerDetailsStatus { loading, loaded, failure }

class CustomerDetailsState extends Equatable {
  const CustomerDetailsState({
    this.status = CustomerDetailsStatus.loading,
    this.details,
    this.failure,
    this.isRefreshing = false,
  });

  final CustomerDetailsStatus status;
  final AdminCustomerDetails? details;
  final Failure? failure;
  final bool isRefreshing;

  CustomerDetailsState copyWith({
    CustomerDetailsStatus? status,
    AdminCustomerDetails? details,
    Failure? failure,
    bool clearFailure = false,
    bool? isRefreshing,
  }) {
    return CustomerDetailsState(
      status: status ?? this.status,
      details: details ?? this.details,
      failure: clearFailure ? null : (failure ?? this.failure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [status, details, failure, isRefreshing];
}
