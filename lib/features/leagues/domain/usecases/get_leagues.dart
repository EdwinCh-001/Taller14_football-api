import '../entities/league.dart';
import '../repositories/league_repository.dart';

class GetLeagues {
  const GetLeagues(this.repository);

  final LeagueRepository repository;

  Future<List<League>> call() => repository.getLeagues();
}
