import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

class DioClient {
  static const apiToken = String.fromEnvironment('FOOTBALL_DATA_TOKEN');

  Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {if (apiToken.isNotEmpty) 'X-Auth-Token': apiToken},
      ),
    );
  }
}
