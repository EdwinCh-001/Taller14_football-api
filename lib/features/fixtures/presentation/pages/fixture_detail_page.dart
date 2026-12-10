import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/fixture_detail.dart';
import '../../domain/usecases/get_fixture_detail.dart';
import '../widgets/error_view.dart';
import '../widgets/fixture_score.dart';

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

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                detail.homeTeamName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                score,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Expanded(
              child: Text(
                detail.awayTeamName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _DetailRow(
          label: 'Liga',
          value: '${detail.leagueName} - ${detail.leagueCountry}',
        ),
        if (round != null) _DetailRow(label: 'Jornada', value: round),
        if (venue != null) _DetailRow(label: 'Estadio', value: venue),
        _DetailRow(label: 'Fecha y hora', value: localDate),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(title: Text(label), trailing: Text(value)),
    );
  }
}
