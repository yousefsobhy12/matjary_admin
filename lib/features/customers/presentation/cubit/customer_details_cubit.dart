import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customer_details.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_state.dart';

class CustomerDetailsCubit extends Cubit<CustomerDetailsState> {
  CustomerDetailsCubit({
    required this.customerId,
    required this._getCustomerDetails,
  }) : super(const CustomerDetailsState());

  final String customerId;
  final GetCustomerDetails _getCustomerDetails;

  Future<void> load() async {
    if (state.status != CustomerDetailsStatus.loaded) {
      emit(
        state.copyWith(
          status: CustomerDetailsStatus.loading,
          clearFailure: true,
        ),
      );
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getCustomerDetails(customerId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.status == CustomerDetailsStatus.loaded
              ? CustomerDetailsStatus.loaded
              : CustomerDetailsStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (details) => emit(
        state.copyWith(
          status: CustomerDetailsStatus.loaded,
          details: details,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }
}
