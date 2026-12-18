import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';

class GetProducts {
  const GetProducts(this._repository);

  final ProductsRepository _repository;

  Future<Either<Failure, ProductsPageResult>> call(ProductsQuery query) =>
      _repository.getProductsPage(query);
}
