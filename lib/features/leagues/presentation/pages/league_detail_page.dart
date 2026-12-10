import 'package:material_ui/material_ui.dart';

import '../../domain/entities/league.dart';

class LeagueDetailPage extends StatelessWidget {
  const LeagueDetailPage({super.key, required this.league});

  final League league;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(league.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: league.logo.isEmpty
                ? const CircleAvatar(
                    radius: 48,
                    child: Icon(Icons.sports_soccer, size: 48),
                  )
                : CircleAvatar(
                    radius: 48,
                    backgroundImage: NetworkImage(league.logo),
                  ),
          ),
          const SizedBox(height: 24),
          Text(
            league.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _DetailRow(label: 'ID', value: league.id.toString()),
          _DetailRow(label: 'Pais', value: league.country),
          _DetailRow(label: 'Tipo', value: league.type),
        ],
      ),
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
