import 'package:dio/dio.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/dio_client.dart';
import '../models/fixture_detail_model.dart';
import '../models/fixture_model.dart';

class FixturesRemoteDataSource {
  FixturesRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient().create();

  final Dio _dio;

  Future<List<FixtureModel>> getFixturesByDate(DateTime date) async {
    if (DioClient.apiToken.isEmpty) {
      throw const AppFailure(
        type: AppFailureType.configuration,
        message: 'No se ha configurado el token de football-data.org.',
        technicalDetails:
            'Ejecuta con --dart-define=FOOTBALL_DATA_TOKEN=TU_TOKEN',
      );
    }

    final normalized = DateTime(date.year, date.month, date.day);
    final dateString =
        '${normalized.year.toString().padLeft(4, '0')}-${normalized.month.toString().padLeft(2, '0')}-${normalized.day.toString().padLeft(2, '0')}';

    final response = await _dio.get<Map<String, dynamic>>(
      '/matches',
      queryParameters: {'date': dateString},
    );
    final body = response.data;
    if (body == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió una respuesta vacía.',
      );
    }
    final data = body['matches'];
    if (data is! List) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La respuesta de partidos tiene un formato inesperado.',
        technicalDetails: 'El campo matches no es una lista.',
      );
    }

    return data.map((item) {
      if (item is! Map) {
        throw const AppFailure(
          type: AppFailureType.invalidResponse,
          message: 'La API devolvió un partido con formato inesperado.',
        );
      }
      return FixtureModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<FixtureDetailModel> getFixtureById(int id) async {
    if (DioClient.apiToken.isEmpty) {
      throw const AppFailure(
        type: AppFailureType.configuration,
        message: 'No se ha configurado el token de football-data.org.',
        technicalDetails:
            'Ejecuta con --dart-define=FOOTBALL_DATA_TOKEN=TU_TOKEN',
      );
    }

    final response = await _dio.get<Map<String, dynamic>>('/matches/$id');
    final body = response.data;
    if (body == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió una respuesta vacía.',
      );
    }
    if (body['id'] == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'No se encontró el partido solicitado.',
        technicalDetails:
            'La respuesta no contiene el identificador del partido.',
      );
    }

    return FixtureDetailModel.fromJson(body);
  }
}
