import '../../domain/entities/product_entity.dart';
import '../datasources/remote/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Product Repository - Abstraction layer for product data
abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts();
  Future<ProductEntity> getProductConfiguration({
    required String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  });
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource _remoteDatasource;

  ProductRepositoryImpl(this._remoteDatasource);

  @override
  Future<List<ProductEntity>> getProducts() async {
    try {
      final models = await _remoteDatasource.getProducts();
      return models; // Models extend Entity
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ProductEntity> getProductConfiguration({
    required String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  }) async {
    try {
      final model = await _remoteDatasource.getProductConfiguration(
        productId: productId,
        applicationSource: applicationSource,
        sourceMetadata: sourceMetadata,
      );
      return model; // Model extends Entity
    } catch (e) {
      rethrow;
    }
  }
}

