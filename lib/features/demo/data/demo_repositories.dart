import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/demo/data/demo_store.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';

/// Repository wrappers that make the guest demo airtight: while the
/// demo session is active every call is answered from the in-memory
/// [DemoStore] and the wrapped real (Supabase) repository is never
/// invoked, so a demo visitor cannot read or write real store data
/// and there are no demo credentials to leak. Outside the demo each
/// wrapper is a transparent pass-through, so real mode is unchanged.

class DemoAwareOverviewRepository implements OverviewRepository {
  DemoAwareOverviewRepository(this._real, this._session);

  final OverviewRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, OverviewStats>> getOverview() {
    if (!_session.isActive) return _real.getOverview();
    return Future.value(right(_session.store.overview(DateTime.now())));
  }
}

class DemoAwareOrdersRepository implements OrdersRepository {
  DemoAwareOrdersRepository(this._real, this._session);

  final OrdersRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, List<AdminOrderSummary>>> getOrders() {
    if (!_session.isActive) return _real.getOrders();
    return Future.value(right(_session.store.orderSummaries()));
  }

  @override
  Future<Either<Failure, AdminOrderDetails>> getOrderDetails(String orderId) {
    if (!_session.isActive) return _real.getOrderDetails(orderId);
    return Future.value(_session.store.orderDetails(orderId));
  }

  @override
  Future<Either<Failure, OrderStatus>> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) {
    if (!_session.isActive) {
      return _real.updateOrderStatus(orderId, newStatus);
    }
    return Future.value(_session.store.updateOrderStatus(orderId, newStatus));
  }
}

class DemoAwareProductsRepository implements ProductsRepository {
  DemoAwareProductsRepository(this._real, this._session);

  final ProductsRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, ProductsPageResult>> getProductsPage(
    ProductsQuery query,
  ) {
    if (!_session.isActive) return _real.getProductsPage(query);
    return Future.value(right(_session.store.productsPage(query)));
  }

  @override
  Future<Either<Failure, List<AdminCategory>>> getCategories() {
    if (!_session.isActive) return _real.getCategories();
    return Future.value(right(List.of(_session.store.categories)));
  }

  @override
  Future<Either<Failure, AdminProductDetails>> getProductDetails(
    String productId,
  ) {
    if (!_session.isActive) return _real.getProductDetails(productId);
    return Future.value(_session.store.productDetails(productId));
  }

  @override
  Future<Either<Failure, AdminProduct>> createProduct(ProductDraft draft) {
    if (!_session.isActive) return _real.createProduct(draft);
    return Future.value(_session.store.createProduct(draft));
  }

  @override
  Future<Either<Failure, AdminProduct>> updateProduct(
    String productId,
    ProductDraft draft,
  ) {
    if (!_session.isActive) return _real.updateProduct(productId, draft);
    return Future.value(_session.store.updateProduct(productId, draft));
  }

  @override
  Future<Either<Failure, void>> setProductActive(
    String productId,
    bool isActive,
  ) {
    if (!_session.isActive) {
      return _real.setProductActive(productId, isActive);
    }
    return Future.value(_session.store.setProductActive(productId, isActive));
  }

  @override
  Future<Either<Failure, List<String>>> deleteProduct(String productId) {
    if (!_session.isActive) return _real.deleteProduct(productId);
    return Future.value(_session.store.deleteProduct(productId));
  }

  @override
  Future<Either<Failure, ProductVariant>> saveVariant(
    String productId,
    String? variantId,
    VariantDraft draft,
  ) {
    if (!_session.isActive) {
      return _real.saveVariant(productId, variantId, draft);
    }
    return Future.value(
      _session.store.saveVariant(productId, variantId, draft),
    );
  }

  @override
  Future<Either<Failure, void>> deleteVariant(String variantId) {
    if (!_session.isActive) return _real.deleteVariant(variantId);
    return Future.value(_session.store.deleteVariant(variantId));
  }

  /// Image upload is the one demo action with no local equivalent:
  /// it is refused with a typed failure the UI turns into
  /// «رفع الصور غير متاح في الوضع التجريبي», and storage is never
  /// called.
  @override
  Future<Either<Failure, List<ProductImage>>> uploadImages(
    AdminProduct product,
    List<PickedProductImage> images,
  ) {
    if (!_session.isActive) return _real.uploadImages(product, images);
    return Future.value(left(const DemoImageUploadFailure()));
  }

  @override
  Future<Either<Failure, String?>> deleteImage(ProductImage image) {
    if (!_session.isActive) return _real.deleteImage(image);
    return Future.value(left(const DemoImageUploadFailure()));
  }

  @override
  Future<Either<Failure, List<ProductImage>>> reorderImages(
    String productId,
    List<ProductImage> ordered,
  ) {
    if (!_session.isActive) return _real.reorderImages(productId, ordered);
    return Future.value(right(const []));
  }
}

class DemoAwareOffersRepository implements OffersRepository {
  DemoAwareOffersRepository(this._real, this._session);

  final OffersRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, List<AdminPromoCode>>> getPromoCodes() {
    if (!_session.isActive) return _real.getPromoCodes();
    return Future.value(right(List.of(_session.store.promoCodes)));
  }

  @override
  Future<Either<Failure, AdminPromoCode>> createPromoCode(
    PromoCodeDraft draft,
  ) {
    if (!_session.isActive) return _real.createPromoCode(draft);
    return Future.value(_session.store.createPromoCode(draft));
  }

  @override
  Future<Either<Failure, AdminPromoCode>> updatePromoCode(
    String promoCodeId,
    PromoCodeDraft draft,
  ) {
    if (!_session.isActive) return _real.updatePromoCode(promoCodeId, draft);
    return Future.value(_session.store.updatePromoCode(promoCodeId, draft));
  }

  @override
  Future<Either<Failure, void>> setPromoCodeActive(
    String promoCodeId,
    bool isActive,
  ) {
    if (!_session.isActive) {
      return _real.setPromoCodeActive(promoCodeId, isActive);
    }
    return Future.value(
      _session.store.setPromoCodeActive(promoCodeId, isActive),
    );
  }

  @override
  Future<Either<Failure, void>> deletePromoCode(String promoCodeId) {
    if (!_session.isActive) return _real.deletePromoCode(promoCodeId);
    return Future.value(_session.store.deletePromoCode(promoCodeId));
  }
}

class DemoAwareShippingRepository implements ShippingRepository {
  DemoAwareShippingRepository(this._real, this._session);

  final ShippingRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, List<AdminShippingRate>>> getShippingRates() {
    if (!_session.isActive) return _real.getShippingRates();
    return Future.value(right(_session.store.sortedShippingRates()));
  }

  @override
  Future<Either<Failure, AdminShippingRate>> updateShippingRate(
    String governorateCode,
    ShippingRateDraft draft,
  ) {
    if (!_session.isActive) {
      return _real.updateShippingRate(governorateCode, draft);
    }
    return Future.value(
      _session.store.updateShippingRate(governorateCode, draft),
    );
  }
}

class DemoAwareCustomersRepository implements CustomersRepository {
  DemoAwareCustomersRepository(this._real, this._session);

  final CustomersRepository _real;
  final DemoSession _session;

  @override
  Future<Either<Failure, List<AdminCustomer>>> getCustomers() {
    if (!_session.isActive) return _real.getCustomers();
    return Future.value(right(_session.store.customers()));
  }

  @override
  Future<Either<Failure, AdminCustomerDetails>> getCustomerDetails(
    String customerId,
  ) {
    if (!_session.isActive) return _real.getCustomerDetails(customerId);
    return Future.value(_session.store.customerDetails(customerId));
  }
}
