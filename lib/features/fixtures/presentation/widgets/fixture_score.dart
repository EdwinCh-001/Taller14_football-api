String fixtureScore({required int? homeGoals, required int? awayGoals}) {
  if (homeGoals == null || awayGoals == null) {
    return 'vs';
  }
  return '$homeGoals - $awayGoals';
}
