enum AppFailureType { invalidResponse, network, configuration }

class AppFailure implements Exception {
  const AppFailure({
    required this.type,
    required this.message,
    this.technicalDetails,
  });

  final AppFailureType type;
  final String message;
  final String? technicalDetails;

  @override
  String toString() => message;
}
