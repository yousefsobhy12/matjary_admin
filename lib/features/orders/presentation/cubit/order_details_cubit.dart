import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_order_details.dart';
import 'package:matjary_admin/features/orders/domain/usecases/update_order_status.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_state.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit({
    required this._orderId,
    required this._getOrderDetails,
    required this._updateOrderStatus,
  }) : super(const OrderDetailsState());

  final String _orderId;
  final GetOrderDetails _getOrderDetails;
  final UpdateOrderStatus _updateOrderStatus;

  Future<void> load() async {
    if (state.details == null) {
      emit(
        state.copyWith(status: OrderDetailsStatus.loading, clearFailure: true),
      );
    }
    final result = await _getOrderDetails(_orderId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.details == null
              ? OrderDetailsStatus.failure
              : OrderDetailsStatus.loaded,
          failure: failure,
        ),
      ),
      (details) => emit(
        state.copyWith(
          status: OrderDetailsStatus.loaded,
          details: details,
          clearFailure: true,
        ),
      ),
    );
  }

  /// Applies a status change through the RPC, then re-reads the
  /// order so status, tracking and payment all reflect the server.
  Future<void> updateStatus(OrderStatus newStatus) async {
    if (state.isUpdating) return;
    emit(
      state.copyWith(
        isUpdating: true,
        clearActionFailure: true,
        clearLastAppliedStatus: true,
      ),
    );
    final result = await _updateOrderStatus(_orderId, newStatus);
    await result.fold(
      (failure) async {
        emit(state.copyWith(isUpdating: false, actionFailure: failure));
        // The order may have moved under us (e.g. another admin);
        // refresh so the buttons match reality.
        await load();
      },
      (applied) async {
        await load();
        emit(state.copyWith(isUpdating: false, lastAppliedStatus: applied));
      },
    );
  }
}
