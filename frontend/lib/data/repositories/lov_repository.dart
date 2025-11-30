import '../../domain/entities/lov_entity.dart';
import '../datasources/remote/lov_remote_datasource.dart';

/// LOV Repository - Abstraction layer for LOV data
abstract class LovRepository {
  Future<List<LovOptionEntity>> getLovOptions(
    String endpoint,
    Map<String, dynamic>? queryParams,
  );
}

class LovRepositoryImpl implements LovRepository {
  final LovRemoteDatasource _remoteDatasource;

  LovRepositoryImpl(this._remoteDatasource);

  @override
  Future<List<LovOptionEntity>> getLovOptions(
    String endpoint,
    Map<String, dynamic>? queryParams,
  ) async {
    try {
      final models = await _remoteDatasource.getLovOptions(endpoint, queryParams);
      return models; // Models extend Entity
    } catch (e) {
      rethrow;
    }
  }
}

