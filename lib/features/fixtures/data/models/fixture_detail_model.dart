import '../../../../core/error/app_failure.dart';
import '../../domain/entities/fixture_detail.dart';
import 'round_parser.dart';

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
    final fixture = _map(json['fixture']);
    final league = _map(json['league']);
    final teams = _map(json['teams']);
    final home = _map(teams['home']);
    final away = _map(teams['away']);
    final venueData = _map(fixture['venue']);
    final statusData = _map(fixture['status']);
    final goals = _map(json['goals']);
    final parsedDate = DateTime.tryParse(fixture['date']?.toString() ?? '');
    final id = (fixture['id'] as num?)?.toInt();

    if (parsedDate == null || id == null) {
      throw const AppFailure(
        type: AppFailureType.invalidResponse,
        message: 'La API devolvió un partido con datos incompletos.',
        technicalDetails: 'Faltan fixture.id o fixture.date.',
      );
    }

    return FixtureDetailModel(
      id: id,
      leagueName: _string(league['name'], 'Liga desconocida'),
      leagueCountry: _string(league['country'], 'País desconocido'),
      round: parseRound(league['round']?.toString()),
      homeTeamName: _string(home['name'], 'Equipo local'),
      awayTeamName: _string(away['name'], 'Equipo visitante'),
      venue: _optionalString(venueData['name']),
      date: parsedDate,
      status: _string(statusData['short'], 'NS'),
      homeGoals: (goals['home'] as num?)?.toInt(),
      awayGoals: (goals['away'] as num?)?.toInt(),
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
  final string = value?.toString().trim();
  return string == null || string.isEmpty ? fallback : string;
}

String? _optionalString(Object? value) {
  final string = value?.toString().trim();
  return string == null || string.isEmpty ? null : string;
}
