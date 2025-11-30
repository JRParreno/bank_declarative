import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/app_exception.dart';
import '../../models/form_model.dart';

/// Form Remote Datasource - Handles API calls for forms
abstract class FormRemoteDatasource {
  Future<FormModel> getFormConfiguration(String formId);
  Future<FormModel> getFormByStep(String stepId);
}

class FormRemoteDatasourceImpl implements FormRemoteDatasource {
  final Dio dio;

  FormRemoteDatasourceImpl(this.dio);

  @override
  Future<FormModel> getFormConfiguration(String formId) async {
    try {
      final response = await dio.get('${ApiConstants.baseUrl}/forms/$formId');

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true && responseData['data'] is Map) {
            return FormModel.fromJson(
              responseData['data'] as Map<String, dynamic>,
            );
          } else {
            throw ServerException(
              message: responseData['message']?.toString() ?? 'Form not found',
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
            : 'Form not found';
        throw ServerException(
          message: errorMsg ?? 'Form not found',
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

  @override
  Future<FormModel> getFormByStep(String stepId) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}/forms/step/$stepId',
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData is Map<String, dynamic>) {
          if (responseData['success'] == true && responseData['data'] is Map) {
            return FormModel.fromJson(
              responseData['data'] as Map<String, dynamic>,
            );
          } else {
            throw ServerException(
              message:
                  responseData['message']?.toString() ??
                  'Form not found for this step',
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
            : 'Form not found for this step';
        throw ServerException(
          message: errorMsg ?? 'Form not found for this step',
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

