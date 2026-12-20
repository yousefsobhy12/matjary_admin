import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_state.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';

/// Customers list with the same search feel as products: 400ms
/// debounce, and a single character never searches (dropping back
/// below two characters clears the filter again).
class CustomersCubit extends Cubit<CustomersState> {
  CustomersCubit({required this._getCustomers}) : super(const CustomersState());

  final GetCustomers _getCustomers;
  Timer? _searchDebounce;

  Future<void> load() async {
    if (state.status != CustomersStatus.loaded) {
      emit(state.copyWith(status: CustomersStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getCustomers();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == CustomersStatus.loaded
              ? CustomersStatus.loaded
              : CustomersStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (customers) => emit(
        state.copyWith(
          status: CustomersStatus.loaded,
          customers: customers,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
    _searchDebounce?.cancel();
    if (!isProductSearchActive(query)) {
      if (state.appliedQuery.isNotEmpty) {
        emit(state.copyWith(appliedQuery: ''));
      }
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!isClosed) emit(state.copyWith(appliedQuery: query));
    });
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
