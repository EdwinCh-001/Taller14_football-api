class FixtureDetail {
  const FixtureDetail({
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
}
