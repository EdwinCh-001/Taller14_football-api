String? parseRound(String? round) {
  final match = RegExp(r' - (\d+)$').firstMatch(round?.trim() ?? '');
  if (match == null) {
    return null;
  }
  return 'Jornada ${match.group(1)}';
}
