import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';

class GetOrders {
  const GetOrders(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, List<AdminOrderSummary>>> call() =>
      _repository.getOrders();
}
