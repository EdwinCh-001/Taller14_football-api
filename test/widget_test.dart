import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:football_api/features/fixtures/data/models/fixture_detail_model.dart';
import 'package:football_api/features/fixtures/data/models/fixture_model.dart';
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

  test('mapea un partido de football-data.org para la lista y el detalle', () {
    final json = {
      'id': 87,
      'utcDate': '2026-12-10T19:00:00Z',
      'status': 'TIMED',
      'minute': null,
      'matchday': 14,
      'venue': 'Estadio de prueba',
      'competition': {
        'id': 2021,
        'name': 'Premier League',
        'emblem': 'https://example.test/competition.png',
      },
      'area': {'name': 'England'},
      'homeTeam': {
        'name': 'Equipo local',
        'crest': 'https://example.test/home.png',
      },
      'awayTeam': {
        'name': 'Equipo visitante',
        'crest': 'https://example.test/away.png',
      },
      'score': {
        'fullTime': {'home': 2, 'away': 1},
      },
    };

    final fixture = FixtureModel.fromJson(json);
    final detail = FixtureDetailModel.fromJson(json);

    expect(fixture.id, 87);
    expect(fixture.leagueName, 'Premier League');
    expect(fixture.homeGoals, 2);
    expect(detail.leagueCountry, 'England');
    expect(detail.round, 'Jornada 14');
    expect(detail.venue, 'Estadio de prueba');
  });

  testWidgets('La app muestra partidos y conserva home al volver del detalle', (
    WidgetTester tester,
  ) async {
    final repository = _FakeFixturesRepository();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MyApp(
        getFixturesByDate: GetFixturesByDate(repository),
        getFixtureDetail: GetFixtureDetail(repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Partidos'), findsOneWidget);
    expect(find.byTooltip('Seleccionar fecha'), findsOneWidget);
    expect(find.text('LOCAL'), findsOneWidget);
    expect(find.text('VISITANTE'), findsOneWidget);
    expect(find.text('MARCADOR'), findsOneWidget);

    await tester.tap(find.text('Equipo local').first);
    await tester.pumpAndSettle();

    expect(repository.detailIds, [45]);
    expect(find.text('vs'), findsOneWidget);
    expect(find.text('Detalle del partido'), findsOneWidget);
    expect(find.text('LOCAL'), findsOneWidget);
    expect(find.text('VISITANTE'), findsOneWidget);
    expect(find.text('MARCADOR'), findsOneWidget);
    expect(find.text('Competición'), findsOneWidget);
    expect(find.text('País'), findsOneWidget);
    expect(find.text('Fecha y hora local'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Partidos'), findsOneWidget);
    expect(repository.listCalls, 1);
  });
}
