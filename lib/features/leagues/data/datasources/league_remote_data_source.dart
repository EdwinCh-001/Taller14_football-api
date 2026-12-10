import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../models/league_model.dart';

class LeagueRemoteDataSource {
  LeagueRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient().create();

  final Dio _dio;

  Future<List<LeagueModel>> getLeagues() async {
    if (DioClient.apiToken.isEmpty) {
      throw const FormatException(
        'Falta el token. Ejecuta con --dart-define=FOOTBALL_DATA_TOKEN=TU_TOKEN',
      );
    }

    final response = await _dio.get<Map<String, dynamic>>('/competitions');
    final body = response.data ?? {};
    final data = body['competitions'];
    if (data is! List) {
      return [];
    }

    return data
        .whereType<Map>()
        .map((item) => LeagueModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
