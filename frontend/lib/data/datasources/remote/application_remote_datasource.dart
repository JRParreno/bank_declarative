import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/app_exception.dart';

/// Application Remote Datasource - Handles API calls for application submissions
abstract class ApplicationRemoteDatasource {
  Future<Map<String, dynamic>> submitApplication(
    String productId,
    Map<String, dynamic> stepData,
    String applicationSource,
    Map<String, dynamic>? sourceMetadata,
  );
}

class ApplicationRemoteDatasourceImpl implements ApplicationRemoteDatasource {
  final Dio dio;

  ApplicationRemoteDatasourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> submitApplication(
    String productId,
    Map<String, dynamic> stepData,
    String applicationSource,
    Map<String, dynamic>? sourceMetadata,
  ) async {
    try {
      final response = await dio.post(
        '${ApiConstants.baseUrl}/products/$productId/applications',
        data: {
          'step_data': stepData,
          'application_source': applicationSource,
          'source_metadata': sourceMetadata ?? {},
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true) {
            return responseData;
          } else {
            throw ServerException(
              message: responseData['message']?.toString() ?? 'Failed to submit application',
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
            : 'Failed to submit application';
        throw ServerException(
          message: errorMsg ?? 'Failed to submit application',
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

