import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/data/datasources/supabase_orders_data_source.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseOrdersDataSource? _dataSource;

  @override
  Future<Either<Failure, List<AdminOrderSummary>>> getOrders() =>
      _guard((dataSource) => dataSource.fetchOrders());

  @override
  Future<Either<Failure, AdminOrderDetails>> getOrderDetails(String orderId) =>
      _guard((dataSource) => dataSource.fetchOrderDetails(orderId));

  @override
  Future<Either<Failure, OrderStatus>> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) => _guard((dataSource) => dataSource.updateOrderStatus(orderId, newStatus));

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function(SupabaseOrdersDataSource dataSource) run,
  ) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await run(dataSource));
    } catch (error) {
      return Left(_mapFailure(error));
    }
  }

  /// The RPCs raise stable `matjary:<code>` messages; map them to
  /// typed failures so the UI shows localized text, never raw SQL.
  Failure _mapFailure(Object error) {
    final text = error.toString();
    if (text.contains('matjary:not_admin')) {
      return const NotAdminFailure();
    }
    if (text.contains('matjary:invalid_order_transition')) {
      return const InvalidOrderTransitionFailure();
    }
    if (text.contains('matjary:order_not_paid')) {
      return const OrderNotPaidFailure();
    }
    if (text.contains('matjary:order_not_found')) {
      return const OrderNotFoundFailure();
    }
    final lower = text.toLowerCase();
    if (lower.contains('socket') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection') ||
        lower.contains('clientexception')) {
      return const NetworkFailure();
    }
    return UnexpectedFailure(text);
  }
}
