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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.sports_soccer,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Partidos'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openDatePicker,
            tooltip: 'Seleccionar fecha',
            icon: const Icon(Icons.calendar_month),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.primaryContainer,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, const Color(0xFF0A5134)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.calendar_month, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FECHA SELECCIONADA',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateLabel[0].toUpperCase() + dateLabel.substring(1),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.sports_soccer,
                              size: 38,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            noFixturesText,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Prueba seleccionar otra fecha.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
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
                    padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'PARTIDOS DEL DÍA',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                            Text(
                              '${fixtures.length} ${fixtures.length == 1 ? 'partido' : 'partidos'}',
                              maxLines: 1,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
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
