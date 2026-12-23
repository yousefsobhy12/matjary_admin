import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

/// In-memory-only flag + dataset for the guest demo.
///
/// The demo never touches Supabase: when [isActive] is true every
/// repository wrapper in `demo_repositories.dart` answers from
/// [store] instead of delegating to the real (Supabase) repository.
/// Nothing here is persisted -- a page reload, exiting the demo, or
/// re-entering it reseeds the sample data from scratch, so visitors
/// can mutate freely without affecting the real store or each other.
class DemoSession {
  DemoSession({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    store = DemoStore.seeded(_clock());
  }

  final DateTime Function() _clock;

  bool _isActive = false;
  bool get isActive => _isActive;

  late DemoStore store;

  /// Starts a fresh demo session with freshly seeded sample data.
  void enter() {
    store = DemoStore.seeded(_clock());
    _isActive = true;
  }

  /// Ends the demo and drops every local mutation.
  void exit() {
    _isActive = false;
    store = DemoStore.seeded(_clock());
  }
}

class _DemoOrder {
  _DemoOrder({
    required this.details,
    required this.customerId,
    required this.itemProductIds,
  });

  AdminOrderDetails details;
  final String customerId;

  /// Product id per item line, parallel to `details.items`; order
  /// snapshots carry no product id, but the demo needs the link for
  /// stock restore on cancel and the delete-with-orders rule.
  final List<String> itemProductIds;
}

/// The shared sample dataset behind every demo section, so an order
/// advanced in Orders is reflected in Overview and Customers, a
/// product price edited in Products shows in low-stock, and so on.
/// All names/phones are fictional (`0100 000 000x`).
class DemoStore {
  DemoStore.seeded(DateTime now) {
    _seed(now);
  }

  final List<AdminCategory> categories = [];
  final List<AdminProduct> products = [];
  final List<ProductVariant> variants = [];
  final List<AdminPromoCode> promoCodes = [];
  final List<AdminShippingRate> shippingRates = [];
  final List<AdminCustomer> _customers = [];
  final Map<String, List<CustomerAddress>> _addresses = {};
  final List<_DemoOrder> _orders = [];

  int _productCounter = 0;
  int _variantCounter = 0;
  int _promoCounter = 0;

  // ------------------------------------------------------------------
  // Overview
  // ------------------------------------------------------------------

  OverviewStats overview(DateTime now) {
    final sorted = [..._orders]
      ..sort((a, b) => b.details.placedAt.compareTo(a.details.placedAt));
    final byStatus = <OrderStatus, int>{};
    for (final order in _orders) {
      byStatus.update(
        order.details.status,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final lowStock =
        products
            .where(
              (p) => p.isActive && p.stock <= OverviewStats.lowStockThreshold,
            )
            .map(
              (p) => LowStockProduct(
                id: p.id,
                nameAr: p.nameAr,
                nameEn: p.nameEn,
                stock: p.stock,
                price: p.price,
              ),
            )
            .toList()
          ..sort((a, b) => a.stock.compareTo(b.stock));
    return computeOverviewStats(
      recentOrders: [
        for (final order in _orders)
          OrderRecord(
            id: order.details.id,
            status: order.details.status,
            total: order.details.total,
            placedAt: order.details.placedAt,
          ),
      ],
      ordersByStatus: byStatus,
      latestOrders: [
        for (final order in sorted.take(8))
          LatestOrder(
            id: order.details.id,
            status: order.details.status,
            total: order.details.total,
            placedAt: order.details.placedAt,
            customerName: order.details.customerName,
          ),
      ],
      lowStockProducts: lowStock,
      now: now,
    );
  }

  // ------------------------------------------------------------------
  // Orders
  // ------------------------------------------------------------------

  List<AdminOrderSummary> orderSummaries() {
    final sorted = [..._orders]
      ..sort((a, b) => b.details.placedAt.compareTo(a.details.placedAt));
    return [for (final order in sorted) _summaryOf(order.details)];
  }

  AdminOrderSummary _summaryOf(AdminOrderDetails details) {
    return AdminOrderSummary(
      id: details.id,
      status: details.status,
      paymentMethod: details.paymentMethod,
      total: details.total,
      placedAt: details.placedAt,
      itemCount: details.itemCount,
      customerName: details.customerName,
    );
  }

  Either<Failure, AdminOrderDetails> orderDetails(String orderId) {
    final order = _findOrder(orderId);
    if (order == null) return left(const OrderNotFoundFailure());
    return right(order.details);
  }

  /// Mirrors the `admin_update_order_status` RPC rules locally:
  /// legal transitions only, an unpaid online order cannot be
  /// confirmed, cancel restores stock and promo usage, tracking
  /// follows the status.
  Either<Failure, OrderStatus> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) {
    final order = _findOrder(orderId);
    if (order == null) return left(const OrderNotFoundFailure());
    final details = order.details;
    final isForward = details.status.nextStatus == newStatus;
    final isCancel =
        newStatus == OrderStatus.cancelled && details.status.canCancel;
    if (!isForward && !isCancel) {
      return left(const InvalidOrderTransitionFailure());
    }
    if (newStatus == OrderStatus.confirmed && details.isAwaitingPayment) {
      return left(const OrderNotPaidFailure());
    }

    if (isCancel) {
      for (var i = 0; i < details.items.length; i++) {
        final productId = order.itemProductIds[i];
        final index = products.indexWhere((p) => p.id == productId);
        if (index >= 0) {
          products[index] = _productWith(
            products[index],
            stock: products[index].stock + details.items[i].quantity,
          );
        }
      }
      final code = details.promoCode;
      if (code != null) {
        final index = promoCodes.indexWhere((p) => p.code == code);
        if (index >= 0 && promoCodes[index].usedCount > 0) {
          promoCodes[index] = _promoWith(
            promoCodes[index],
            usedCount: promoCodes[index].usedCount - 1,
          );
        }
      }
    }

    order.details = _detailsWith(
      details,
      status: newStatus,
      tracking: _trackingFor(newStatus, details.tracking),
      payment: _paymentFor(newStatus, details.payment),
    );
    return right(newStatus);
  }

  OrderTracking _trackingFor(OrderStatus status, OrderTracking? current) {
    final courierName = current?.courierName ?? 'مندوب تجريبي';
    final courierPhone = current?.courierPhone ?? '0100 000 0099';
    return switch (status) {
      OrderStatus.pending => const OrderTracking(
        status: DeliveryStatus.pending,
      ),
      OrderStatus.confirmed || OrderStatus.preparing => OrderTracking(
        status: DeliveryStatus.preparing,
        estimatedDeliveryAt: DateTime.now().add(const Duration(minutes: 45)),
      ),
      OrderStatus.shipped => OrderTracking(
        status: DeliveryStatus.onTheWay,
        courierName: courierName,
        courierPhone: courierPhone,
        estimatedDeliveryAt: DateTime.now().add(const Duration(minutes: 30)),
      ),
      OrderStatus.delivered => OrderTracking(
        status: DeliveryStatus.delivered,
        courierName: courierName,
        courierPhone: courierPhone,
      ),
      OrderStatus.cancelled => const OrderTracking(
        status: DeliveryStatus.cancelled,
      ),
    };
  }

  OrderPayment? _paymentFor(OrderStatus status, OrderPayment? current) {
    if (current == null) return null;
    if (status == OrderStatus.delivered &&
        current.method == OrderPaymentMethod.cashOnDelivery) {
      return OrderPayment(
        method: current.method,
        status: OrderPaymentStatus.paid,
        amount: current.amount,
        provider: current.provider,
      );
    }
    if (status == OrderStatus.cancelled &&
        current.status == OrderPaymentStatus.pending) {
      return OrderPayment(
        method: current.method,
        status: OrderPaymentStatus.cancelled,
        amount: current.amount,
        provider: current.provider,
      );
    }
    return current;
  }

  _DemoOrder? _findOrder(String orderId) {
    for (final order in _orders) {
      if (order.details.id == orderId) return order;
    }
    return null;
  }

  // ------------------------------------------------------------------
  // Products
  // ------------------------------------------------------------------

  ProductsPageResult productsPage(ProductsQuery query) {
    final term = productSearchTerm(query.searchText);
    bool matchesSearch(AdminProduct product) {
      if (term.isEmpty) return true;
      return normalizeSearchText(product.nameAr).contains(term) ||
          normalizeSearchText(product.nameEn).contains(term) ||
          product.slug.contains(term);
    }

    bool matchesCategory(AdminProduct product) =>
        query.categoryId == null || product.categoryId == query.categoryId;

    final scoped = products
        .where((p) => matchesSearch(p) && matchesCategory(p))
        .toList();
    final counts = ProductStatusCounts(
      active: scoped.where((p) => p.isActive).length,
      inactive: scoped.where((p) => !p.isActive).length,
    );
    final filtered = scoped.where((p) {
      return switch (query.status) {
        ProductStatusFilter.all => true,
        ProductStatusFilter.active => p.isActive,
        ProductStatusFilter.inactive => !p.isActive,
      };
    }).toList();
    final start = query.page * query.pageSize;
    final page = start >= filtered.length
        ? const <AdminProduct>[]
        : filtered.sublist(
            start,
            (start + query.pageSize).clamp(0, filtered.length),
          );
    return ProductsPageResult(
      products: [for (final product in page) _summaryProduct(product)],
      totalCount: filtered.length,
      page: query.page,
      pageSize: query.pageSize,
      counts: counts,
    );
  }

  AdminProductSummary _summaryProduct(AdminProduct product) {
    return AdminProductSummary(
      id: product.id,
      categoryId: product.categoryId,
      slug: product.slug,
      nameAr: product.nameAr,
      nameEn: product.nameEn,
      price: product.price,
      compareAtPrice: product.compareAtPrice,
      stock: product.stock,
      isFeatured: product.isFeatured,
      isActive: product.isActive,
      variantCount: variants.where((v) => v.productId == product.id).length,
    );
  }

  Either<Failure, AdminProductDetails> productDetails(String productId) {
    final product = _findProduct(productId);
    if (product == null) return left(const ProductNotFoundFailure());
    return right(
      AdminProductDetails(
        product: product,
        variants: [
          for (final variant in variants)
            if (variant.productId == productId) variant,
        ],
        images: const [],
        categories: List.of(categories),
      ),
    );
  }

  Either<Failure, AdminProduct> createProduct(ProductDraft draft) {
    if (products.any((p) => p.slug == draft.slug)) {
      return left(const DuplicateValueFailure());
    }
    final product = AdminProduct(
      id: 'demo-product-new-${++_productCounter}',
      categoryId: draft.categoryId,
      slug: draft.slug,
      nameAr: draft.nameAr,
      nameEn: draft.nameEn,
      descriptionAr: draft.descriptionAr,
      descriptionEn: draft.descriptionEn,
      price: draft.price,
      compareAtPrice: draft.compareAtPrice,
      stock: draft.stock,
      isFeatured: draft.isFeatured,
      isActive: draft.isActive,
    );
    products.insert(0, product);
    return right(product);
  }

  Either<Failure, AdminProduct> updateProduct(
    String productId,
    ProductDraft draft,
  ) {
    final index = products.indexWhere((p) => p.id == productId);
    if (index < 0) return left(const ProductNotFoundFailure());
    if (products.any((p) => p.id != productId && p.slug == draft.slug)) {
      return left(const DuplicateValueFailure());
    }
    final updated = AdminProduct(
      id: productId,
      categoryId: draft.categoryId,
      slug: draft.slug,
      nameAr: draft.nameAr,
      nameEn: draft.nameEn,
      descriptionAr: draft.descriptionAr,
      descriptionEn: draft.descriptionEn,
      price: draft.price,
      compareAtPrice: draft.compareAtPrice,
      stock: draft.stock,
      isFeatured: draft.isFeatured,
      isActive: draft.isActive,
    );
    products[index] = updated;
    return right(updated);
  }

  Either<Failure, void> setProductActive(String productId, bool isActive) {
    final index = products.indexWhere((p) => p.id == productId);
    if (index < 0) return left(const ProductNotFoundFailure());
    products[index] = _productWith(products[index], isActive: isActive);
    return right(null);
  }

  Either<Failure, List<String>> deleteProduct(String productId) {
    if (_findProduct(productId) == null) {
      return left(const ProductNotFoundFailure());
    }
    final referenced = _orders.any(
      (order) => order.itemProductIds.contains(productId),
    );
    if (referenced) return left(const ProductHasOrdersFailure());
    products.removeWhere((p) => p.id == productId);
    variants.removeWhere((v) => v.productId == productId);
    return right(const []);
  }

  Either<Failure, ProductVariant> saveVariant(
    String productId,
    String? variantId,
    VariantDraft draft,
  ) {
    if (_findProduct(productId) == null) {
      return left(const ProductNotFoundFailure());
    }
    if (variants.any((v) => v.id != variantId && v.sku == draft.sku)) {
      return left(const DuplicateValueFailure());
    }
    final variant = ProductVariant(
      id: variantId ?? 'demo-variant-new-${++_variantCounter}',
      productId: productId,
      sku: draft.sku,
      size: draft.size,
      colorAr: draft.colorAr,
      colorEn: draft.colorEn,
      priceDelta: draft.priceDelta,
      stock: draft.stock,
      isActive: draft.isActive,
    );
    final index = variants.indexWhere((v) => v.id == variant.id);
    if (index >= 0) {
      variants[index] = variant;
    } else {
      variants.add(variant);
    }
    return right(variant);
  }

  Either<Failure, void> deleteVariant(String variantId) {
    variants.removeWhere((v) => v.id == variantId);
    return right(null);
  }

  AdminProduct? _findProduct(String productId) {
    for (final product in products) {
      if (product.id == productId) return product;
    }
    return null;
  }

  AdminProduct _productWith(
    AdminProduct product, {
    int? stock,
    bool? isActive,
  }) {
    return AdminProduct(
      id: product.id,
      categoryId: product.categoryId,
      slug: product.slug,
      nameAr: product.nameAr,
      nameEn: product.nameEn,
      descriptionAr: product.descriptionAr,
      descriptionEn: product.descriptionEn,
      price: product.price,
      compareAtPrice: product.compareAtPrice,
      stock: stock ?? product.stock,
      isFeatured: product.isFeatured,
      isActive: isActive ?? product.isActive,
    );
  }

  // ------------------------------------------------------------------
  // Offers
  // ------------------------------------------------------------------

  Either<Failure, AdminPromoCode> createPromoCode(PromoCodeDraft draft) {
    if (promoCodes.any(
      (p) => p.code.toLowerCase() == draft.code.toLowerCase(),
    )) {
      return left(const DuplicatePromoCodeFailure());
    }
    final promo = AdminPromoCode(
      id: 'demo-promo-new-${++_promoCounter}',
      code: draft.code,
      discountType: draft.discountType,
      discountValue: draft.discountValue,
      minOrderAmount: draft.minOrderAmount,
      maxDiscountAmount: draft.maxDiscountAmount,
      startsAt: draft.startsAt,
      expiresAt: draft.expiresAt,
      usageLimit: draft.usageLimit,
      usedCount: 0,
      isActive: draft.isActive,
    );
    promoCodes.insert(0, promo);
    return right(promo);
  }

  Either<Failure, AdminPromoCode> updatePromoCode(
    String promoCodeId,
    PromoCodeDraft draft,
  ) {
    final index = promoCodes.indexWhere((p) => p.id == promoCodeId);
    if (index < 0) return left(const PromoNotFoundFailure());
    if (promoCodes.any(
      (p) =>
          p.id != promoCodeId &&
          p.code.toLowerCase() == draft.code.toLowerCase(),
    )) {
      return left(const DuplicatePromoCodeFailure());
    }
    final updated = AdminPromoCode(
      id: promoCodeId,
      code: draft.code,
      discountType: draft.discountType,
      discountValue: draft.discountValue,
      minOrderAmount: draft.minOrderAmount,
      maxDiscountAmount: draft.maxDiscountAmount,
      startsAt: draft.startsAt,
      expiresAt: draft.expiresAt,
      usageLimit: draft.usageLimit,
      usedCount: promoCodes[index].usedCount,
      isActive: draft.isActive,
    );
    promoCodes[index] = updated;
    return right(updated);
  }

  Either<Failure, void> setPromoCodeActive(String promoCodeId, bool isActive) {
    final index = promoCodes.indexWhere((p) => p.id == promoCodeId);
    if (index < 0) return left(const PromoNotFoundFailure());
    promoCodes[index] = promoCodes[index].copyWith(isActive: isActive);
    return right(null);
  }

  Either<Failure, void> deletePromoCode(String promoCodeId) {
    final index = promoCodes.indexWhere((p) => p.id == promoCodeId);
    if (index < 0) return left(const PromoNotFoundFailure());
    if (promoCodes[index].hasBeenUsed) {
      return left(const PromoHasOrdersFailure());
    }
    promoCodes.removeAt(index);
    return right(null);
  }

  AdminPromoCode _promoWith(AdminPromoCode promo, {required int usedCount}) {
    return AdminPromoCode(
      id: promo.id,
      code: promo.code,
      discountType: promo.discountType,
      discountValue: promo.discountValue,
      minOrderAmount: promo.minOrderAmount,
      maxDiscountAmount: promo.maxDiscountAmount,
      startsAt: promo.startsAt,
      expiresAt: promo.expiresAt,
      usageLimit: promo.usageLimit,
      usedCount: usedCount,
      isActive: promo.isActive,
    );
  }

  // ------------------------------------------------------------------
  // Shipping
  // ------------------------------------------------------------------

  List<AdminShippingRate> sortedShippingRates() {
    return [...shippingRates]..sort((a, b) => a.fee.compareTo(b.fee));
  }

  Either<Failure, AdminShippingRate> updateShippingRate(
    String governorateCode,
    ShippingRateDraft draft,
  ) {
    final index = shippingRates.indexWhere(
      (r) => r.governorateCode == governorateCode,
    );
    if (index < 0) return left(const UnexpectedFailure('demo_rate_not_found'));
    final updated = shippingRates[index].copyWith(
      fee: draft.fee,
      minDeliveryDays: draft.minDeliveryDays,
      maxDeliveryDays: draft.maxDeliveryDays,
      isActive: draft.isActive,
    );
    shippingRates[index] = updated;
    return right(updated);
  }

  // ------------------------------------------------------------------
  // Customers
  // ------------------------------------------------------------------

  List<AdminCustomer> customers() {
    return aggregateCustomers(_customers, [
      for (final order in _orders)
        CustomerOrderRecord(
          userId: order.customerId,
          status: order.details.status,
          total: order.details.total,
          placedAt: order.details.placedAt,
        ),
    ]);
  }

  Either<Failure, AdminCustomerDetails> customerDetails(String customerId) {
    final aggregated = customers();
    AdminCustomer? customer;
    for (final candidate in aggregated) {
      if (candidate.id == customerId) customer = candidate;
    }
    if (customer == null) return left(const CustomerNotFoundFailure());
    final own =
        _orders.where((order) => order.customerId == customerId).toList()
          ..sort((a, b) => b.details.placedAt.compareTo(a.details.placedAt));
    return right(
      AdminCustomerDetails(
        customer: customer,
        addresses: List.of(_addresses[customerId] ?? const []),
        orders: [for (final order in own) _summaryOf(order.details)],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Seed data (fictional, internally consistent)
  // ------------------------------------------------------------------

  void _seed(DateTime now) {
    categories.addAll(const [
      AdminCategory(
        id: 'demo-cat-electronics',
        slug: 'electronics',
        nameAr: 'إلكترونيات',
        nameEn: 'Electronics',
        isActive: true,
        sortOrder: 1,
      ),
      AdminCategory(
        id: 'demo-cat-home',
        slug: 'home',
        nameAr: 'المنزل',
        nameEn: 'Home',
        isActive: true,
        sortOrder: 2,
      ),
      AdminCategory(
        id: 'demo-cat-fashion',
        slug: 'fashion',
        nameAr: 'الأزياء',
        nameEn: 'Fashion',
        isActive: true,
        sortOrder: 3,
      ),
      AdminCategory(
        id: 'demo-cat-beauty',
        slug: 'beauty',
        nameAr: 'الجمال',
        nameEn: 'Beauty',
        isActive: true,
        sortOrder: 4,
      ),
      AdminCategory(
        id: 'demo-cat-sports',
        slug: 'sports',
        nameAr: 'الرياضة',
        nameEn: 'Sports',
        isActive: true,
        sortOrder: 5,
      ),
      AdminCategory(
        id: 'demo-cat-grocery',
        slug: 'grocery',
        nameAr: 'البقالة',
        nameEn: 'Grocery',
        isActive: true,
        sortOrder: 6,
      ),
    ]);

    AdminProduct product(
      String id,
      String categoryId,
      String slug,
      String nameAr,
      String nameEn,
      double price,
      double? compareAt,
      int stock, {
      bool featured = false,
      bool active = true,
    }) {
      return AdminProduct(
        id: id,
        categoryId: categoryId,
        slug: slug,
        nameAr: nameAr,
        nameEn: nameEn,
        descriptionAr: 'منتج تجريبي ضمن بيانات الوضع التجريبي.',
        descriptionEn: 'Sample product from the demo dataset.',
        price: price,
        compareAtPrice: compareAt,
        stock: stock,
        isFeatured: featured,
        isActive: active,
      );
    }

    products.addAll([
      product(
        'demo-product-headphones',
        'demo-cat-electronics',
        'wireless-headphones',
        'سماعات لاسلكية',
        'Wireless Headphones',
        1299,
        1699,
        24,
        featured: true,
      ),
      product(
        'demo-product-smartwatch',
        'demo-cat-electronics',
        'smart-watch',
        'ساعة ذكية',
        'Smart Watch',
        2499,
        null,
        4,
        featured: true,
      ),
      product(
        'demo-product-phone-case',
        'demo-cat-electronics',
        'phone-case',
        'جراب هاتف',
        'Phone Case',
        249,
        null,
        60,
      ),
      product(
        'demo-product-blender',
        'demo-cat-home',
        'electric-blender',
        'خلاط كهربائي',
        'Electric Blender',
        1899,
        2299,
        12,
      ),
      product(
        'demo-product-coffee-maker',
        'demo-cat-home',
        'coffee-maker',
        'ماكينة قهوة',
        'Coffee Maker',
        3299,
        null,
        3,
        featured: true,
      ),
      product(
        'demo-product-desk-lamp',
        'demo-cat-home',
        'desk-lamp',
        'مصباح مكتب',
        'Desk Lamp',
        549,
        null,
        18,
      ),
      product(
        'demo-product-kettle',
        'demo-cat-home',
        'electric-kettle',
        'غلاية كهربائية',
        'Electric Kettle',
        799,
        999,
        6,
        active: false,
      ),
      product(
        'demo-product-tshirt',
        'demo-cat-fashion',
        'cotton-tshirt',
        'قميص قطني',
        'Cotton T-Shirt',
        399,
        499,
        45,
      ),
      product(
        'demo-product-shoes',
        'demo-cat-fashion',
        'running-shoes',
        'حذاء جري',
        'Running Shoes',
        1749,
        null,
        9,
      ),
      product(
        'demo-product-backpack',
        'demo-cat-fashion',
        'backpack',
        'حقيبة ظهر',
        'Backpack',
        899,
        null,
        0,
      ),
      product(
        'demo-product-skincare',
        'demo-cat-beauty',
        'skincare-set',
        'مجموعة العناية بالبشرة',
        'Skincare Set',
        749,
        949,
        15,
        featured: true,
      ),
      product(
        'demo-product-yoga-mat',
        'demo-cat-sports',
        'yoga-mat',
        'سجادة يوغا',
        'Yoga Mat',
        449,
        null,
        7,
      ),
      product(
        'demo-product-olive-oil',
        'demo-cat-grocery',
        'olive-oil',
        'زيت زيتون بكر',
        'Extra Virgin Olive Oil',
        329,
        null,
        30,
      ),
    ]);

    variants.addAll(const [
      ProductVariant(
        id: 'demo-variant-case-black',
        productId: 'demo-product-phone-case',
        sku: 'PHONE-CASE-BLACK',
        colorAr: 'أسود',
        colorEn: 'Black',
        priceDelta: 0,
        stock: 35,
        isActive: true,
      ),
      ProductVariant(
        id: 'demo-variant-case-blue',
        productId: 'demo-product-phone-case',
        sku: 'PHONE-CASE-BLUE',
        colorAr: 'أزرق',
        colorEn: 'Blue',
        priceDelta: 20,
        stock: 25,
        isActive: true,
      ),
      ProductVariant(
        id: 'demo-variant-tshirt-m',
        productId: 'demo-product-tshirt',
        sku: 'COTTON-TSHIRT-M',
        size: 'M',
        colorAr: 'أبيض',
        colorEn: 'White',
        priceDelta: 0,
        stock: 20,
        isActive: true,
      ),
      ProductVariant(
        id: 'demo-variant-tshirt-l',
        productId: 'demo-product-tshirt',
        sku: 'COTTON-TSHIRT-L',
        size: 'L',
        colorAr: 'أبيض',
        colorEn: 'White',
        priceDelta: 0,
        stock: 25,
        isActive: true,
      ),
      ProductVariant(
        id: 'demo-variant-shoes-42',
        productId: 'demo-product-shoes',
        sku: 'RUNNING-SHOES-42',
        size: '42',
        priceDelta: 0,
        stock: 5,
        isActive: true,
      ),
      ProductVariant(
        id: 'demo-variant-shoes-43',
        productId: 'demo-product-shoes',
        sku: 'RUNNING-SHOES-43',
        size: '43',
        priceDelta: 0,
        stock: 4,
        isActive: true,
      ),
    ]);

    promoCodes.addAll([
      AdminPromoCode(
        id: 'demo-promo-welcome10',
        code: 'WELCOME10',
        discountType: DiscountType.percent,
        discountValue: 10,
        minOrderAmount: 500,
        maxDiscountAmount: 200,
        usageLimit: 100,
        usedCount: 3,
        isActive: true,
      ),
      const AdminPromoCode(
        id: 'demo-promo-save100',
        code: 'SAVE100',
        discountType: DiscountType.fixed,
        discountValue: 100,
        minOrderAmount: 1000,
        usedCount: 0,
        isActive: true,
      ),
      AdminPromoCode(
        id: 'demo-promo-summer15',
        code: 'SUMMER15',
        discountType: DiscountType.percent,
        discountValue: 15,
        minOrderAmount: 800,
        maxDiscountAmount: 300,
        expiresAt: now.add(const Duration(days: 30)),
        usageLimit: 50,
        usedCount: 1,
        isActive: true,
      ),
      AdminPromoCode(
        id: 'demo-promo-old20',
        code: 'OLD20',
        discountType: DiscountType.percent,
        discountValue: 20,
        minOrderAmount: 0,
        expiresAt: now.subtract(const Duration(days: 10)),
        usedCount: 2,
        isActive: false,
      ),
    ]);

    shippingRates.addAll(const [
      AdminShippingRate(
        governorateCode: 'cairo',
        nameAr: 'القاهرة',
        nameEn: 'Cairo',
        fee: 50,
        minDeliveryDays: 1,
        maxDeliveryDays: 2,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'giza',
        nameAr: 'الجيزة',
        nameEn: 'Giza',
        fee: 55,
        minDeliveryDays: 1,
        maxDeliveryDays: 2,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'qalyubia',
        nameAr: 'القليوبية',
        nameEn: 'Qalyubia',
        fee: 60,
        minDeliveryDays: 1,
        maxDeliveryDays: 3,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'monufia',
        nameAr: 'المنوفية',
        nameEn: 'Monufia',
        fee: 70,
        minDeliveryDays: 2,
        maxDeliveryDays: 3,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'alexandria',
        nameAr: 'الإسكندرية',
        nameEn: 'Alexandria',
        fee: 75,
        minDeliveryDays: 2,
        maxDeliveryDays: 3,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'sharqia',
        nameAr: 'الشرقية',
        nameEn: 'Sharqia',
        fee: 75,
        minDeliveryDays: 2,
        maxDeliveryDays: 3,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'gharbia',
        nameAr: 'الغربية',
        nameEn: 'Gharbia',
        fee: 75,
        minDeliveryDays: 2,
        maxDeliveryDays: 3,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'fayoum',
        nameAr: 'الفيوم',
        nameEn: 'Fayoum',
        fee: 75,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'dakahlia',
        nameAr: 'الدقهلية',
        nameEn: 'Dakahlia',
        fee: 80,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'beheira',
        nameAr: 'البحيرة',
        nameEn: 'Beheira',
        fee: 80,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'beni_suef',
        nameAr: 'بني سويف',
        nameEn: 'Beni Suef',
        fee: 80,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'kafr_el_sheikh',
        nameAr: 'كفر الشيخ',
        nameEn: 'Kafr El Sheikh',
        fee: 85,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'port_said',
        nameAr: 'بورسعيد',
        nameEn: 'Port Said',
        fee: 85,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'ismailia',
        nameAr: 'الإسماعيلية',
        nameEn: 'Ismailia',
        fee: 85,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'suez',
        nameAr: 'السويس',
        nameEn: 'Suez',
        fee: 85,
        minDeliveryDays: 2,
        maxDeliveryDays: 4,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'damietta',
        nameAr: 'دمياط',
        nameEn: 'Damietta',
        fee: 90,
        minDeliveryDays: 3,
        maxDeliveryDays: 5,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'minya',
        nameAr: 'المنيا',
        nameEn: 'Minya',
        fee: 90,
        minDeliveryDays: 3,
        maxDeliveryDays: 5,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'asyut',
        nameAr: 'أسيوط',
        nameEn: 'Asyut',
        fee: 95,
        minDeliveryDays: 3,
        maxDeliveryDays: 5,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'sohag',
        nameAr: 'سوهاج',
        nameEn: 'Sohag',
        fee: 100,
        minDeliveryDays: 3,
        maxDeliveryDays: 6,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'qena',
        nameAr: 'قنا',
        nameEn: 'Qena',
        fee: 110,
        minDeliveryDays: 4,
        maxDeliveryDays: 6,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'luxor',
        nameAr: 'الأقصر',
        nameEn: 'Luxor',
        fee: 120,
        minDeliveryDays: 4,
        maxDeliveryDays: 7,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'matrouh',
        nameAr: 'مطروح',
        nameEn: 'Matrouh',
        fee: 120,
        minDeliveryDays: 4,
        maxDeliveryDays: 7,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'aswan',
        nameAr: 'أسوان',
        nameEn: 'Aswan',
        fee: 130,
        minDeliveryDays: 5,
        maxDeliveryDays: 7,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'red_sea',
        nameAr: 'البحر الأحمر',
        nameEn: 'Red Sea',
        fee: 130,
        minDeliveryDays: 5,
        maxDeliveryDays: 7,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'north_sinai',
        nameAr: 'شمال سيناء',
        nameEn: 'North Sinai',
        fee: 140,
        minDeliveryDays: 5,
        maxDeliveryDays: 8,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'south_sinai',
        nameAr: 'جنوب سيناء',
        nameEn: 'South Sinai',
        fee: 140,
        minDeliveryDays: 5,
        maxDeliveryDays: 8,
        isActive: true,
      ),
      AdminShippingRate(
        governorateCode: 'new_valley',
        nameAr: 'الوادي الجديد',
        nameEn: 'New Valley',
        fee: 140,
        minDeliveryDays: 5,
        maxDeliveryDays: 8,
        isActive: true,
      ),
    ]);

    void customer(
      String id,
      String name,
      String phone,
      int registeredDaysAgo,
      String governorateCode,
      String city,
      String street,
    ) {
      final rate = shippingRates.firstWhere(
        (r) => r.governorateCode == governorateCode,
      );
      _customers.add(
        AdminCustomer(
          id: id,
          name: name,
          phone: phone,
          registeredAt: now.subtract(Duration(days: registeredDaysAgo)),
          orderCount: 0,
          totalSpend: 0,
        ),
      );
      _addresses[id] = [
        CustomerAddress(
          id: '$id-address-1',
          label: 'المنزل',
          recipientName: name,
          phone: phone,
          governorateCode: governorateCode,
          governorateAr: rate.nameAr,
          governorateEn: rate.nameEn,
          city: city,
          street: street,
          building: '12',
          floor: '3',
          apartment: '7',
          isDefault: true,
        ),
      ];
    }

    customer(
      'demo-customer-1',
      'أحمد سامي',
      '0100 000 0001',
      90,
      'cairo',
      'مدينة نصر',
      'شارع مصطفى النحاس',
    );
    customer(
      'demo-customer-2',
      'مريم خالد',
      '0100 000 0002',
      75,
      'giza',
      'الدقي',
      'شارع التحرير',
    );
    customer(
      'demo-customer-3',
      'عمر حسن',
      '0100 000 0003',
      60,
      'alexandria',
      'سموحة',
      'شارع فوزي معاذ',
    );
    customer(
      'demo-customer-4',
      'سارة محمود',
      '0100 000 0004',
      45,
      'qalyubia',
      'بنها',
      'شارع الكورنيش',
    );
    customer(
      'demo-customer-5',
      'كريم عادل',
      '0100 000 0005',
      30,
      'dakahlia',
      'المنصورة',
      'شارع الجمهورية',
    );
    customer(
      'demo-customer-6',
      'نور الدين علي',
      '0100 000 0006',
      14,
      'sharqia',
      'الزقازيق',
      'شارع الجلاء',
    );

    // A second address for one customer, so the details page shows
    // the default badge among several addresses.
    _addresses['demo-customer-1']!.add(
      const CustomerAddress(
        id: 'demo-customer-1-address-2',
        label: 'العمل',
        recipientName: 'أحمد سامي',
        phone: '0100 000 0001',
        governorateCode: 'cairo',
        governorateAr: 'القاهرة',
        governorateEn: 'Cairo',
        city: 'التجمع الخامس',
        street: 'شارع التسعين',
        building: '5',
        floor: '1',
        apartment: '2',
        isDefault: false,
      ),
    );

    void order({
      required String id,
      required String customerId,
      required OrderStatus status,
      required OrderPaymentMethod method,
      required int daysAgo,
      required List<(String, int, String?, String?)> items,
      String? promoCode,
      double discount = 0,
      String? notes,
    }) {
      final customerRecord = _customers.firstWhere((c) => c.id == customerId);
      final address = _addresses[customerId]!.first;
      final rate = shippingRates.firstWhere(
        (r) => r.governorateCode == address.governorateCode,
      );
      final lines = <OrderItemLine>[];
      final productIds = <String>[];
      var subtotal = 0.0;
      for (final (productId, quantity, variantAr, variantEn) in items) {
        final productRecord = _findProduct(productId)!;
        final lineTotal = productRecord.price * quantity;
        subtotal += lineTotal;
        productIds.add(productId);
        lines.add(
          OrderItemLine(
            nameAr: productRecord.nameAr,
            nameEn: productRecord.nameEn,
            variantAr: variantAr,
            variantEn: variantEn,
            unitPrice: productRecord.price,
            quantity: quantity,
            lineTotal: lineTotal,
          ),
        );
      }
      final total = subtotal - discount + rate.fee;
      final placedAt = DateTime(
        now.year,
        now.month,
        now.day,
        11,
        30,
      ).subtract(Duration(days: daysAgo));
      final paymentStatus = switch ((method, status)) {
        (_, OrderStatus.cancelled) => OrderPaymentStatus.cancelled,
        (OrderPaymentMethod.cashOnDelivery, OrderStatus.delivered) =>
          OrderPaymentStatus.paid,
        (OrderPaymentMethod.cashOnDelivery, _) => OrderPaymentStatus.pending,
        (_, OrderStatus.pending) when id == 'd3m00002' =>
          OrderPaymentStatus.pending,
        _ => OrderPaymentStatus.paid,
      };
      _orders.add(
        _DemoOrder(
          customerId: customerId,
          itemProductIds: productIds,
          details: AdminOrderDetails(
            id: id,
            status: status,
            paymentMethod: method,
            subtotal: subtotal,
            discountAmount: discount,
            shippingFee: rate.fee,
            total: total,
            placedAt: placedAt,
            customerName: customerRecord.name,
            customerPhone: customerRecord.phone,
            promoCode: promoCode,
            notes: notes,
            address: ShippingAddressSnapshot(
              recipientName: address.recipientName,
              phone: address.phone,
              governorateAr: address.governorateAr,
              governorateEn: address.governorateEn,
              city: address.city,
              street: address.street,
              building: address.building,
              floor: address.floor,
              apartment: address.apartment,
              label: address.label,
            ),
            items: lines,
            payment: OrderPayment(
              method: method,
              status: paymentStatus,
              amount: total,
              provider: method.isOnline ? 'Paymob (test)' : null,
            ),
            tracking: _trackingFor(status, null),
          ),
        ),
      );
    }

    order(
      id: 'd3m00001',
      customerId: 'demo-customer-1',
      status: OrderStatus.pending,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 0,
      items: [('demo-product-headphones', 1, null, null)],
      notes: 'يرجى الاتصال قبل الوصول.',
    );
    order(
      id: 'd3m00002',
      customerId: 'demo-customer-2',
      status: OrderStatus.pending,
      method: OrderPaymentMethod.card,
      daysAgo: 0,
      items: [('demo-product-skincare', 1, null, null)],
    );
    order(
      id: 'd3m00003',
      customerId: 'demo-customer-3',
      status: OrderStatus.confirmed,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 1,
      items: [
        ('demo-product-tshirt', 2, 'M · أبيض', 'M · White'),
        ('demo-product-phone-case', 1, 'أسود', 'Black'),
      ],
    );
    order(
      id: 'd3m00004',
      customerId: 'demo-customer-4',
      status: OrderStatus.preparing,
      method: OrderPaymentMethod.card,
      daysAgo: 2,
      items: [('demo-product-blender', 1, null, null)],
      promoCode: 'WELCOME10',
      discount: 190,
    );
    order(
      id: 'd3m00005',
      customerId: 'demo-customer-5',
      status: OrderStatus.shipped,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 3,
      items: [('demo-product-shoes', 1, '42', '42')],
    );
    order(
      id: 'd3m00006',
      customerId: 'demo-customer-6',
      status: OrderStatus.delivered,
      method: OrderPaymentMethod.card,
      daysAgo: 4,
      items: [('demo-product-yoga-mat', 1, null, null)],
    );
    order(
      id: 'd3m00007',
      customerId: 'demo-customer-1',
      status: OrderStatus.delivered,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 5,
      items: [
        ('demo-product-olive-oil', 2, null, null),
        ('demo-product-desk-lamp', 1, null, null),
      ],
    );
    order(
      id: 'd3m00008',
      customerId: 'demo-customer-2',
      status: OrderStatus.cancelled,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 6,
      items: [('demo-product-backpack', 1, null, null)],
    );
    order(
      id: 'd3m00009',
      customerId: 'demo-customer-3',
      status: OrderStatus.delivered,
      method: OrderPaymentMethod.card,
      daysAgo: 8,
      items: [('demo-product-smartwatch', 1, null, null)],
      promoCode: 'SUMMER15',
      discount: 300,
    );
    order(
      id: 'd3m00010',
      customerId: 'demo-customer-4',
      status: OrderStatus.delivered,
      method: OrderPaymentMethod.cashOnDelivery,
      daysAgo: 11,
      items: [('demo-product-coffee-maker', 1, null, null)],
    );
    order(
      id: 'd3m00011',
      customerId: 'demo-customer-5',
      status: OrderStatus.delivered,
      method: OrderPaymentMethod.wallet,
      daysAgo: 13,
      items: [
        ('demo-product-headphones', 1, null, null),
        ('demo-product-phone-case', 1, 'أزرق', 'Blue'),
      ],
    );
  }

  AdminOrderDetails _detailsWith(
    AdminOrderDetails details, {
    required OrderStatus status,
    required OrderTracking tracking,
    required OrderPayment? payment,
  }) {
    return AdminOrderDetails(
      id: details.id,
      status: status,
      paymentMethod: details.paymentMethod,
      subtotal: details.subtotal,
      discountAmount: details.discountAmount,
      shippingFee: details.shippingFee,
      total: details.total,
      placedAt: details.placedAt,
      address: details.address,
      items: details.items,
      customerName: details.customerName,
      customerPhone: details.customerPhone,
      promoCode: details.promoCode,
      notes: details.notes,
      payment: payment,
      tracking: tracking,
    );
  }
}
