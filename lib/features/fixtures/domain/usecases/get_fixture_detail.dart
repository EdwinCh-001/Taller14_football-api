import '../entities/fixture_detail.dart';
import '../repositories/fixtures_repository.dart';

class GetFixtureDetail {
  const GetFixtureDetail(this.repository);

  final FixturesRepository repository;

  Future<FixtureDetail> call(int id) => repository.getFixtureById(id);
}
