import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/fixture.dart';
import '../../domain/entities/fixture_detail.dart';
import '../../domain/repositories/fixtures_repository.dart';
import '../datasources/fixtures_remote_data_source.dart';

class FixturesRepositoryImpl implements FixturesRepository {
  FixturesRepositoryImpl(this.dataSource);

  final FixturesRemoteDataSource dataSource;

  @override
  Future<List<Fixture>> getFixturesByDate(DateTime date) =>
      _execute('cargar partidos del ${_formatDate(date)}', () async {
        final models = await dataSource.getFixturesByDate(date);
        return models.map((model) => model.toEntity()).toList();
      });

  @override
  Future<FixtureDetail> getFixtureById(int id) =>
      _execute('cargar el partido $id', () async {
        final model = await dataSource.getFixtureById(id);
        return model.toEntity();
      });

  Future<T> _execute<T>(String action, Future<T> Function() operation) async {
    try {
      return await operation();
    } on AppFailure catch (error, stackTrace) {
      developer.log(
        'No se pudo $action: ${error.message}'
        '${error.technicalDetails == null ? '' : ' Detalle: ${error.technicalDetails}'}',
        name: 'FixturesRepository',
        stackTrace: stackTrace,
      );
      rethrow;
    } on DioException catch (error, stackTrace) {
      final responseBody = error.response?.data;
      final responseMessage = responseBody is Map
          ? responseBody['message']?.toString()
          : null;
      final statusCode = error.response?.statusCode;
      final failure = AppFailure(
        type: AppFailureType.network,
        message: 'No se pudo conectar para $action.',
        technicalDetails: [
          if (statusCode != null) 'HTTP $statusCode',
          if (responseMessage != null && responseMessage.isNotEmpty)
            responseMessage
          else
            error.message ?? error.type.name,
        ].join(': '),
      );
      developer.log(
        '${failure.message} ${failure.technicalDetails}',
        name: 'FixturesRepository',
        stackTrace: stackTrace,
      );
      throw failure;
    } catch (error, stackTrace) {
      developer.log(
        'Error inesperado al $action: $error',
        name: 'FixturesRepository',
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
