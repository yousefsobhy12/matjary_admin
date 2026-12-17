import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required this._getOrders}) : super(const OrdersState());

  final GetOrders _getOrders;

  Future<void> load() async {
    if (state.status != OrdersStatus.loaded) {
      emit(state.copyWith(status: OrdersStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getOrders();
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == OrdersStatus.loaded
              ? OrdersStatus.loaded
              : OrdersStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (orders) => emit(
        state.copyWith(
          status: OrdersStatus.loaded,
          orders: orders,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  void setStatusFilter(OrderStatus? status) {
    emit(
      status == null
          ? state.copyWith(clearStatusFilter: true)
          : state.copyWith(statusFilter: status),
    );
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }
}
