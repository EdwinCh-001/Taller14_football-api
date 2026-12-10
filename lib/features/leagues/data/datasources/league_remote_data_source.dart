import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../models/league_model.dart';

class LeagueRemoteDataSource {
  LeagueRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient().create();

  final Dio _dio;

  Future<List<LeagueModel>> getLeagues() async {
    if (DioClient.apiKey.isEmpty) {
      throw const FormatException(
        'Falta la API key. Ejecuta la app con --dart-define=API_FOOTBALL_KEY=TU_KEY',
      );
    }

    final response = await _dio.get<Map<String, dynamic>>('/leagues');
    final body = response.data ?? {};
    final data = body['response'];
    if (data is! List) {
      return [];
    }

    return data
        .whereType<Map>()
        .map((item) => LeagueModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
