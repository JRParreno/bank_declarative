import '../../domain/entities/form_entity.dart';
import '../datasources/remote/form_remote_datasource.dart';
import '../models/form_model.dart';

/// Form Repository - Abstraction layer for form data
abstract class FormRepository {
  Future<FormEntity> getFormConfiguration(String formId);
  Future<FormEntity> getFormByStep(String stepId);
}

class FormRepositoryImpl implements FormRepository {
  final FormRemoteDatasource _remoteDatasource;

  FormRepositoryImpl(this._remoteDatasource);

  @override
  Future<FormEntity> getFormConfiguration(String formId) async {
    try {
      final model = await _remoteDatasource.getFormConfiguration(formId);
      return model; // Model extends Entity
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<FormEntity> getFormByStep(String stepId) async {
    try {
      final model = await _remoteDatasource.getFormByStep(stepId);
      return model; // Model extends Entity
    } catch (e) {
      rethrow;
    }
  }
}

