import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:football_api/features/fixtures/data/models/round_parser.dart';
import 'package:football_api/features/fixtures/domain/entities/fixture.dart';
import 'package:football_api/features/fixtures/domain/entities/fixture_detail.dart';
import 'package:football_api/features/fixtures/domain/repositories/fixtures_repository.dart';
import 'package:football_api/features/fixtures/domain/usecases/get_fixture_detail.dart';
import 'package:football_api/features/fixtures/domain/usecases/get_fixtures_by_date.dart';
import 'package:football_api/main.dart';

class _FakeFixturesRepository implements FixturesRepository {
  int listCalls = 0;
  final detailIds = <int>[];
  DateTime? receivedDate;

  final fixture = Fixture(
    id: 45,
    date: DateTime(2026, 12, 10, 20),
    status: 'NS',
    elapsed: null,
    leagueId: 10,
    leagueName: 'Liga de prueba',
    leagueCountry: 'País de prueba',
    leagueLogo: '',
    homeTeamName: 'Equipo local',
    homeTeamLogo: '',
    awayTeamName: 'Equipo visitante',
    awayTeamLogo: '',
    homeGoals: null,
    awayGoals: null,
  );

  @override
  Future<List<Fixture>> getFixturesByDate(DateTime date) async {
    listCalls++;
    receivedDate = date;
    return [fixture];
  }

  @override
  Future<FixtureDetail> getFixtureById(int id) async {
    detailIds.add(id);
    return FixtureDetail(
      id: id,
      leagueName: 'Liga de prueba',
      leagueCountry: 'País de prueba',
      round: null,
      homeTeamName: 'Equipo local',
      awayTeamName: 'Equipo visitante',
      venue: null,
      date: fixture.date,
      status: 'NS',
      homeGoals: null,
      awayGoals: null,
    );
  }
}

void main() {
  test('GetFixturesByDate normaliza la fecha a ano, mes y dia', () async {
    final repository = _FakeFixturesRepository();
    final useCase = GetFixturesByDate(repository);

    await useCase(DateTime(2026, 12, 10, 23, 59));

    expect(repository.receivedDate, DateTime(2026, 12, 10));
  });

  test('parseRound solo devuelve rondas con numero al final', () {
    expect(parseRound('Regular Season - 12'), 'Jornada 12');
    expect(parseRound('Group Stage - 3'), 'Jornada 3');
    expect(parseRound('Round of 16'), isNull);
    expect(parseRound('Quarter-finals'), isNull);
    expect(parseRound('Final'), isNull);
    expect(parseRound(null), isNull);
  });

  testWidgets('La app muestra partidos y conserva home al volver del detalle', (
    WidgetTester tester,
  ) async {
    final repository = _FakeFixturesRepository();
    await tester.pumpWidget(
      MyApp(
        getFixturesByDate: GetFixturesByDate(repository),
        getFixtureDetail: GetFixtureDetail(repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Partidos'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month), findsOneWidget);

    await tester.tap(find.text('Equipo local\nEquipo visitante'));
    await tester.pumpAndSettle();

    expect(repository.detailIds, [45]);
    expect(find.text('vs'), findsOneWidget);
    expect(find.text('Detalle del partido'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Partidos'), findsOneWidget);
    expect(repository.listCalls, 1);
  });
}
