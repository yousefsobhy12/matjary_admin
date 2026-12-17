import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';

abstract interface class OrdersRepository {
  /// Latest orders, newest first (capped; filter/search run
  /// client-side over this list).
  Future<Either<Failure, List<AdminOrderSummary>>> getOrders();

  Future<Either<Failure, AdminOrderDetails>> getOrderDetails(String orderId);

  /// Moves an order through the `admin_update_order_status` RPC and
  /// returns the new status. Illegal transitions, non-admin callers
  /// and unpaid online confirms come back as typed failures.
  Future<Either<Failure, OrderStatus>> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  );
}
