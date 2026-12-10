class Fixture {
  const Fixture({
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
}
