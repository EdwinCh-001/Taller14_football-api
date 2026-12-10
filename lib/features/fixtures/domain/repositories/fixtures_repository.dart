import '../entities/fixture.dart';
import '../entities/fixture_detail.dart';

abstract class FixturesRepository {
  Future<List<Fixture>> getFixturesByDate(DateTime date);

  Future<FixtureDetail> getFixtureById(int id);
}
