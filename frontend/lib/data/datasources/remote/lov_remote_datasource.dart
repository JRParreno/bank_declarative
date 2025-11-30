import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/app_exception.dart';
import '../../models/lov_model.dart';

/// LOV Remote Datasource - Handles API calls for LOV data
abstract class LovRemoteDatasource {
  Future<List<LovOptionModel>> getLovOptions(
    String lovName,
    Map<String, dynamic>? queryParams,
  );
}

class LovRemoteDatasourceImpl implements LovRemoteDatasource {
  final Dio dio;

  LovRemoteDatasourceImpl(this.dio);

  @override
  Future<List<LovOptionModel>> getLovOptions(
    String lovName,
    Map<String, dynamic>? queryParams,
  ) async {
    try {
      // Extract lov_name from endpoint path if full path is provided
      String endpoint = lovName;
      if (lovName.startsWith('/api/v1/lov/')) {
        endpoint = lovName.replaceFirst('/api/v1/lov/', '');
      } else if (lovName.startsWith('/lov/')) {
        endpoint = lovName.replaceFirst('/lov/', '');
      }

      final response = await dio.get(
        '${ApiConstants.baseUrl}/lov/$endpoint',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true && responseData['data'] is List) {
            final dataList = responseData['data'] as List<dynamic>;
            return dataList
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return LovOptionModel.fromJson(item);
                  }
                  return null;
                })
                .whereType<LovOptionModel>()
                .toList();
          } else {
            throw ServerException(
              message: responseData['message']?.toString() ?? 'LOV not found',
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
            : 'LOV not found';
        throw ServerException(
          message: errorMsg ?? 'LOV not found',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Network error occurred';
      if (e.response != null && e.response?.data is Map) {
        errorMessage =
            (e.response!.data as Map)['message']?.toString() ??
            e.message ??
            errorMessage;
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

