import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/fixture_detail.dart';
import '../../domain/usecases/get_fixture_detail.dart';
import '../widgets/error_view.dart';
import '../widgets/fixture_score.dart';
import '../widgets/fixture_status.dart';

class FixtureDetailPage extends StatefulWidget {
  const FixtureDetailPage({
    super.key,
    required this.fixtureId,
    required this.getFixtureDetail,
  });

  final int fixtureId;
  final GetFixtureDetail getFixtureDetail;

  @override
  State<FixtureDetailPage> createState() => _FixtureDetailPageState();
}

class _FixtureDetailPageState extends State<FixtureDetailPage> {
  late Future<FixtureDetail> _future;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del partido')),
      body: FutureBuilder<FixtureDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error!, onRetry: _retry);
          }

          final detail = snapshot.data;
          if (detail == null) {
            return const ErrorView(
              error: FormatException('La respuesta no contiene el partido.'),
            );
          }
          return _FixtureDetailContent(detail: detail);
        },
      ),
    );
  }

  void _retry() {
    setState(_loadDetail);
  }

  void _loadDetail() {
    _future = widget.getFixtureDetail(widget.fixtureId);
  }
}

class _FixtureDetailContent extends StatelessWidget {
  const _FixtureDetailContent({required this.detail});

  final FixtureDetail detail;

  @override
  Widget build(BuildContext context) {
    final score = fixtureScore(
      homeGoals: detail.homeGoals,
      awayGoals: detail.awayGoals,
    );
    final localDate = DateFormat(
      'dd/MM/yyyy HH:mm',
      'es_ES',
    ).format(detail.date.toLocal());
    final venue = detail.venue;
    final round = detail.round;

    final theme = Theme.of(context);
    final detailRows = <Widget>[
      _DetailRow(
        icon: Icons.emoji_events_outlined,
        label: 'Competición',
        value: detail.leagueName,
      ),
      _DetailRow(
        icon: Icons.public,
        label: 'País',
        value: detail.leagueCountry,
      ),
      if (round != null)
        _DetailRow(
          icon: Icons.format_list_numbered,
          label: 'Jornada',
          value: round,
        ),
      if (venue != null)
        _DetailRow(
          icon: Icons.stadium_outlined,
          label: 'Estadio',
          value: venue,
        ),
      _DetailRow(
        icon: Icons.calendar_month_outlined,
        label: 'Fecha y hora local',
        value: localDate,
      ),
      _DetailRow(
        icon: Icons.flag_outlined,
        label: 'Estado',
        value: fixtureStatusLabel(detail.status),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, const Color(0xFF0A5134)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '${detail.leagueName} · ${detail.leagueCountry}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _TeamScoreColumn(
                      label: 'LOCAL',
                      name: detail.homeTeamName,
                    ),
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 78),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'MARCADOR',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white70,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          score,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _TeamScoreColumn(
                      label: 'VISITANTE',
                      name: detail.awayTeamName,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'INFORMACIÓN DEL PARTIDO',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < detailRows.length; index++) ...[
                detailRows[index],
                if (index < detailRows.length - 1)
                  Divider(
                    height: 1,
                    indent: 58,
                    color: theme.colorScheme.outlineVariant,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TeamScoreColumn extends StatelessWidget {
  const _TeamScoreColumn({required this.label, required this.name});

  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white70,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Icon(
            Icons.shield_outlined,
            color: Colors.white.withValues(alpha: 0.9),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
