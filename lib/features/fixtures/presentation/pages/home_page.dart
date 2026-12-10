import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/fixture.dart';
import '../../domain/usecases/get_fixture_detail.dart';
import '../../domain/usecases/get_fixtures_by_date.dart';
import '../constants/date_range.dart';
import '../constants/fixtures_text.dart';
import '../widgets/error_view.dart';
import '../widgets/fixture_tile.dart';
import 'fixture_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.getFixturesByDate,
    required this.getFixtureDetail,
  });

  final GetFixturesByDate getFixturesByDate;
  final GetFixtureDetail getFixtureDetail;

  @override
  State<HomePage> createState() => _HomePageState();
}

DateTime normalizeDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

class _HomePageState extends State<HomePage> {
  late DateTime _selectedDate;
  late Future<List<Fixture>> _future;

  @override
  void initState() {
    super.initState();
    _selectedDate = normalizeDate(DateTime.now());
    _future = widget.getFixturesByDate(_selectedDate);
  }

  void _retry() {
    setState(() {
      _future = widget.getFixturesByDate(_selectedDate);
    });
  }

  Future<void> _openDatePicker() async {
    final today = normalizeDate(DateTime.now());
    final firstDate = today.subtract(
      const Duration(days: fixtureDateRangeDays),
    );
    final lastDate = today.add(const Duration(days: fixtureDateRangeDays));

    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null) {
      return;
    }

    final normalized = normalizeDate(picked);
    if (normalized == _selectedDate) {
      return;
    }

    setState(() {
      _selectedDate = normalized;
      _future = widget.getFixturesByDate(normalized);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat(
      'EEEE d MMMM yyyy',
      'es_ES',
    ).format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partidos'),
        actions: [
          IconButton(
            onPressed: _openDatePicker,
            tooltip: 'Seleccionar fecha',
            icon: const Icon(Icons.calendar_month),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              dateLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Fixture>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error!, onRetry: _retry);
                }

                final fixtures = snapshot.data ?? [];
                if (fixtures.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(noFixturesText, textAlign: TextAlign.center),
                    ),
                  );
                }

                final groups = <int, List<Fixture>>{};
                for (final fixture in fixtures) {
                  groups.putIfAbsent(fixture.leagueId, () => []).add(fixture);
                }

                return RefreshIndicator(
                  onRefresh: () async => _retry(),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      for (final group in groups.values) ...[
                        _LeagueHeader(fixture: group.first),
                        for (final fixture in group)
                          FixtureTile(
                            fixture: fixture,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FixtureDetailPage(
                                    fixtureId: fixture.id,
                                    getFixtureDetail: widget.getFixtureDetail,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LeagueHeader extends StatelessWidget {
  const _LeagueHeader({required this.fixture});

  final Fixture fixture;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          if (fixture.leagueLogo.isNotEmpty)
            Image.network(
              fixture.leagueLogo,
              width: 28,
              height: 28,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.sports_soccer, size: 28),
            )
          else
            const Icon(Icons.sports_soccer, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${fixture.leagueName} - ${fixture.leagueCountry}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
