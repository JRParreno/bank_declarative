import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/app_exception.dart';
import '../../models/product_model.dart';

/// Product Remote Datasource - Handles API calls for products
abstract class ProductRemoteDatasource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductConfiguration({
    required String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  });
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final Dio dio;

  ProductRemoteDatasourceImpl(this.dio);

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await dio.get('${ApiConstants.baseUrl}${ApiConstants.products}');
      
      if (response.statusCode == 200) {
        final responseData = response.data;
        
        // Handle both wrapped and unwrapped responses
        dynamic data;
        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true && responseData.containsKey('data')) {
            data = responseData['data'];
          } else {
            final message = responseData['message']?.toString() ?? 'Failed to load products';
            throw ServerException(
              message: message,
              statusCode: response.statusCode,
            );
          }
        } else if (responseData is List) {
          data = responseData;
        } else {
          throw ServerException(
            message: 'Invalid response format: expected Map or List',
            statusCode: response.statusCode,
          );
        }
        
        if (data is List) {
          return data
              .map((item) {
                try {
                  if (item is Map<String, dynamic>) {
                    return ProductModel.fromJson(item);
                  } else if (item is Map) {
                    // Convert Map<dynamic, dynamic> to Map<String, dynamic>
                    return ProductModel.fromJson(Map<String, dynamic>.from(item));
                  }
                  return null;
                } catch (e) {
                  // Log error but continue processing other items
                  print('Error parsing product: $e');
                  return null;
                }
              })
              .whereType<ProductModel>()
              .toList();
        } else {
          throw ServerException(
            message: 'Invalid response format: data is not a List',
            statusCode: response.statusCode,
          );
        }
      } else {
        final errorMsg = response.data is Map
            ? (response.data as Map)['message']?.toString()
            : 'Failed to load products';
        throw ServerException(
          message: errorMsg ?? 'Failed to load products',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Network error occurred';
      if (e.response != null) {
        if (e.response?.data is Map) {
          errorMessage = (e.response!.data as Map)['message']?.toString() ?? e.message ?? errorMessage;
        } else {
          errorMessage = e.message ?? errorMessage;
        }
      }
      throw NetworkException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        originalError: e,
      );
    } catch (e) {
      throw AppException(message: 'Unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<ProductModel> getProductConfiguration({
    required String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (applicationSource != null) {
        queryParams['application_source'] = applicationSource;
      }
      if (sourceMetadata != null) {
        queryParams.addAll(sourceMetadata);
      }

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.productConfiguration}/$productId/configuration',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      
      if (response.statusCode == 200) {
        final responseData = response.data;
        
        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true && responseData['data'] is Map) {
            final dataMap = responseData['data'];
            if (dataMap is Map<String, dynamic>) {
              return ProductModel.fromJson(dataMap);
            } else if (dataMap is Map) {
              return ProductModel.fromJson(Map<String, dynamic>.from(dataMap));
            } else {
              throw ServerException(
                message: 'Invalid data format: expected Map',
                statusCode: response.statusCode,
              );
            }
          } else {
            final message = responseData['message']?.toString() ?? 'Product not found';
            throw ServerException(
              message: message,
              statusCode: response.statusCode,
            );
          }
        } else {
          throw ServerException(
            message: 'Invalid response format',
            statusCode: response.statusCode,
          );
        }
      } else {
        final errorMsg = response.data is Map
            ? (response.data as Map)['message']?.toString()
            : 'Product not found';
        throw ServerException(
          message: errorMsg ?? 'Product not found',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Network error occurred';
      if (e.response != null && e.response?.data is Map) {
        errorMessage = (e.response!.data as Map)['message']?.toString() ?? e.message ?? errorMessage;
      } else {
        errorMessage = e.message ?? errorMessage;
      }
      throw NetworkException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        originalError: e,
      );
    } catch (e) {
      throw AppException(message: 'Unexpected error occurred: ${e.toString()}');
    }
  }
}

