import '../../domain/entities/league.dart';
import '../../domain/repositories/league_repository.dart';
import '../datasources/league_remote_data_source.dart';

class LeagueRepositoryImpl implements LeagueRepository {
  LeagueRepositoryImpl(this.dataSource);

  final LeagueRemoteDataSource dataSource;

  @override
  Future<List<League>> getLeagues() async {
    final models = await dataSource.getLeagues();
    return models.map((model) => model.toEntity()).toList();
  }
}
