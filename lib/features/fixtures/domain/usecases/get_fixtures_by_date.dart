import '../entities/fixture.dart';
import '../repositories/fixtures_repository.dart';

class GetFixturesByDate {
  const GetFixturesByDate(this.repository);

  final FixturesRepository repository;

  Future<List<Fixture>> call(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return repository.getFixturesByDate(normalized);
  }
}
