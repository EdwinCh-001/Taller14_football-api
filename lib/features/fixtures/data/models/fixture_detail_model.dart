import '../../../../core/error/app_failure.dart';
import '../../domain/entities/fixture_detail.dart';

class FixtureDetailModel {
  const FixtureDetailModel({
    required this.id,
    required this.leagueName,
    required this.leagueCountry,
    required this.round,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.venue,
    required this.date,
    required this.status,
    required this.homeGoals,
    required this.awayGoals,
  });

  final int id;
  final String leagueName;
  final String leagueCountry;
  final String? round;
  final String homeTeamName;
  final String awayTeamName;
  final String? venue;
  final DateTime date;
  final String status;
  final int? homeGoals;
  final int? awayGoals;

  factory FixtureDetailModel.fromJson(Map<String, dynamic> json) {
    final competition = _map(json['competition']);
    final area = _map(json['area']);
    final home = _map(json['homeTeam']);
    final away = _map(json['awayTeam']);
    final score = _map(json['score']);
    final fullTime = _map(score['fullTime']);
    final date = DateTime.tryParse(json['utcDate']?.toString() ?? '');
    final id = (json['id'] as num?)?.toInt();
    final matchday = (json['matchday'] as num?)?.toInt();

    if (date == null || id == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió un partido con datos incompletos.',
        technicalDetails: 'Faltan id o utcDate.',
      );
    }

    return FixtureDetailModel(
      id: id,
      leagueName: _string(competition['name'], 'Competición desconocida'),
      leagueCountry: _string(area['name'], 'País desconocido'),
      round: matchday == null ? null : 'Jornada $matchday',
      homeTeamName: _string(home['name'], 'Equipo local'),
      awayTeamName: _string(away['name'], 'Equipo visitante'),
      venue: _optionalString(json['venue']),
      date: date,
      status: _string(json['status'], 'SCHEDULED'),
      homeGoals: _integer(fullTime['home']),
      awayGoals: _integer(fullTime['away']),
    );
  }

  FixtureDetail toEntity() => FixtureDetail(
    id: id,
    leagueName: leagueName,
    leagueCountry: leagueCountry,
    round: round,
    homeTeamName: homeTeamName,
    awayTeamName: awayTeamName,
    venue: venue,
    date: date,
    status: status,
    homeGoals: homeGoals,
    awayGoals: awayGoals,
  );
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};

String _string(Object? value, String fallback) {
  final result = value?.toString().trim();
  return result == null || result.isEmpty ? fallback : result;
}

String? _optionalString(Object? value) {
  final result = value?.toString().trim();
  return result == null || result.isEmpty ? null : result;
}

int? _integer(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value');
