import '../../../../core/error/app_failure.dart';
import '../../domain/entities/fixture.dart';

class FixtureModel {
  const FixtureModel({
    required this.id,
    required this.date,
    required this.status,
    required this.elapsed,
    required this.leagueId,
    required this.leagueName,
    required this.leagueCountry,
    required this.leagueLogo,
    required this.homeTeamName,
    required this.homeTeamLogo,
    required this.awayTeamName,
    required this.awayTeamLogo,
    required this.homeGoals,
    required this.awayGoals,
  });

  final int id;
  final DateTime date;
  final String status;
  final int? elapsed;
  final int leagueId;
  final String leagueName;
  final String leagueCountry;
  final String leagueLogo;
  final String homeTeamName;
  final String homeTeamLogo;
  final String awayTeamName;
  final String awayTeamLogo;
  final int? homeGoals;
  final int? awayGoals;

  factory FixtureModel.fromJson(Map<String, dynamic> json) {
    final competition = _map(json['competition']);
    final area = _map(json['area']);
    final home = _map(json['homeTeam']);
    final away = _map(json['awayTeam']);
    final score = _map(json['score']);
    final fullTime = _map(score['fullTime']);
    final date = DateTime.tryParse(json['utcDate']?.toString() ?? '');
    final id = (json['id'] as num?)?.toInt();

    if (date == null || id == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió un partido con datos incompletos.',
        technicalDetails: 'Faltan id o utcDate.',
      );
    }

    return FixtureModel(
      id: id,
      date: date,
      status: _string(json['status'], 'SCHEDULED'),
      elapsed: _integer(json['minute']),
      leagueId: (competition['id'] as num?)?.toInt() ?? 0,
      leagueName: _string(competition['name'], 'Competición desconocida'),
      leagueCountry: _string(area['name'], 'País desconocido'),
      leagueLogo: _string(competition['emblem'], ''),
      homeTeamName: _string(home['name'], 'Equipo local'),
      homeTeamLogo: _string(home['crest'], ''),
      awayTeamName: _string(away['name'], 'Equipo visitante'),
      awayTeamLogo: _string(away['crest'], ''),
      homeGoals: _integer(fullTime['home']),
      awayGoals: _integer(fullTime['away']),
    );
  }

  Fixture toEntity() => Fixture(
    id: id,
    date: date,
    status: status,
    elapsed: elapsed,
    leagueId: leagueId,
    leagueName: leagueName,
    leagueCountry: leagueCountry,
    leagueLogo: leagueLogo,
    homeTeamName: homeTeamName,
    homeTeamLogo: homeTeamLogo,
    awayTeamName: awayTeamName,
    awayTeamLogo: awayTeamLogo,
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

int? _integer(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value');
