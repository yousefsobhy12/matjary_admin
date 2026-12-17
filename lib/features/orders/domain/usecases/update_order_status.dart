import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';

class UpdateOrderStatus {
  const UpdateOrderStatus(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, OrderStatus>> call(
    String orderId,
    OrderStatus newStatus,
  ) => _repository.updateOrderStatus(orderId, newStatus);
}
