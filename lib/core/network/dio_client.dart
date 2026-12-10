import 'package:dio/dio.dart';

class DioClient {
  static const apiKey = String.fromEnvironment('API_FOOTBALL_KEY');

  Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://v3.football.api-sports.io/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {if (apiKey.isNotEmpty) 'x-apisports-key': apiKey},
      ),
    );
  }
}
