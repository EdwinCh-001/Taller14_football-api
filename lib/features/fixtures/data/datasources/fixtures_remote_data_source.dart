import 'package:dio/dio.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/dio_client.dart';
import '../models/fixture_detail_model.dart';
import '../models/fixture_model.dart';

class FixturesRemoteDataSource {
  FixturesRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient().create();

  final Dio _dio;

  Future<List<FixtureModel>> getFixturesByDate(DateTime date) async {
    if (DioClient.apiKey.isEmpty) {
      throw const AppFailure(
        type: AppFailureType.configuration,
        message: 'No se ha configurado la clave de acceso a la API.',
        technicalDetails: 'Ejecuta con --dart-define=API_FOOTBALL_KEY=TU_KEY',
      );
    }

    final normalized = DateTime(date.year, date.month, date.day);
    final dateString =
        '${normalized.year.toString().padLeft(4, '0')}-${normalized.month.toString().padLeft(2, '0')}-${normalized.day.toString().padLeft(2, '0')}';

    final response = await _dio.get<Map<String, dynamic>>(
      '/fixtures',
      queryParameters: {'date': dateString},
    );
    final body = response.data;
    if (body == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió una respuesta vacía.',
      );
    }
    _validateApiErrors(body);
    final data = body['response'];
    if (data is! List) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La respuesta de partidos tiene un formato inesperado.',
        technicalDetails: 'El campo response no es una lista.',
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
    if (DioClient.apiKey.isEmpty) {
      throw const AppFailure(
        type: AppFailureType.configuration,
        message: 'No se ha configurado la clave de acceso a la API.',
        technicalDetails: 'Ejecuta con --dart-define=API_FOOTBALL_KEY=TU_KEY',
      );
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '/fixtures',
      queryParameters: {'id': id},
    );
    final body = response.data;
    if (body == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió una respuesta vacía.',
      );
    }
    _validateApiErrors(body);
    final data = body['response'];
    if (data is! List) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La respuesta del partido tiene un formato inesperado.',
        technicalDetails: 'El campo response no es una lista.',
      );
    }
    if (data.isEmpty) {
      throw AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'No se encontró el partido solicitado.',
        technicalDetails: 'No hay resultados para el id $id.',
      );
    }
    if (data.first is! Map) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió un partido con formato inesperado.',
      );
    }

    return FixtureDetailModel.fromJson(
      Map<String, dynamic>.from(data.first as Map),
    );
  }

  void _validateApiErrors(Map<String, dynamic> body) {
    final errors = body['errors'];
    final hasErrors = switch (errors) {
      null => false,
      Map value => value.isNotEmpty,
      List value => value.isNotEmpty,
      String value => value.trim().isNotEmpty,
      bool value => value,
      _ => true,
    };

    if (hasErrors) {
      throw AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API no pudo devolver los partidos.',
        technicalDetails: errors.toString(),
      );
    }
  }
}
