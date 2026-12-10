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
    final fixture = json['fixture'] as Map<String, dynamic>? ?? {};
    final league = json['league'] as Map<String, dynamic>? ?? {};
    final teams = json['teams'] as Map<String, dynamic>? ?? {};
    final home = teams['home'] as Map<String, dynamic>? ?? {};
    final away = teams['away'] as Map<String, dynamic>? ?? {};
    final goals = json['goals'] as Map<String, dynamic>? ?? {};
    final status = fixture['status'] as Map<String, dynamic>? ?? {};
    final dateValue = fixture['date']?.toString();

    return FixtureModel(
      id: (fixture['id'] as num?)?.toInt() ?? 0,
      date: DateTime.tryParse(dateValue ?? '') ?? DateTime.now(),
      status: status['short']?.toString() ?? 'NS',
      elapsed: (status['elapsed'] as num?)?.toInt(),
      leagueId: (league['id'] as num?)?.toInt() ?? 0,
      leagueName: league['name']?.toString() ?? 'Liga desconocida',
      leagueCountry: league['country']?.toString() ?? 'Pais desconocido',
      leagueLogo: league['logo']?.toString() ?? '',
      homeTeamName: home['name']?.toString() ?? 'Equipo local',
      homeTeamLogo: home['logo']?.toString() ?? '',
      awayTeamName: away['name']?.toString() ?? 'Equipo visitante',
      awayTeamLogo: away['logo']?.toString() ?? '',
      homeGoals: (goals['home'] as num?)?.toInt(),
      awayGoals: (goals['away'] as num?)?.toInt(),
    );
  }

  Fixture toEntity() {
    return Fixture(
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
}
