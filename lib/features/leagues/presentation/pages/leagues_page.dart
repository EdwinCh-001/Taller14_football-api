import 'package:material_ui/material_ui.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/league_remote_data_source.dart';
import '../../data/repositories/league_repository_impl.dart';
import '../../domain/entities/league.dart';
import '../../domain/usecases/get_leagues.dart';
import 'league_detail_page.dart';

class LeaguesPage extends StatefulWidget {
  const LeaguesPage({super.key});

  @override
  State<LeaguesPage> createState() => _LeaguesPageState();
}

class _LeaguesPageState extends State<LeaguesPage> {
  late final GetLeagues _getLeagues;
  late Future<List<League>> _future;

  @override
  void initState() {
    super.initState();
    _getLeagues = GetLeagues(LeagueRepositoryImpl(LeagueRemoteDataSource()));
    _future = _getLeagues();
  }

  void _retry() {
    setState(() {
      _future = _getLeagues();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ligas de futbol')),
      body: FutureBuilder<List<League>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    if (DioClient.apiToken.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _retry,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          final leagues = snapshot.data ?? [];
          if (leagues.isEmpty) {
            return const Center(child: Text('No hay ligas disponibles'));
          }

          return RefreshIndicator(
            onRefresh: () async => _retry(),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: leagues.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final league = leagues[index];
                return Card(
                  child: ListTile(
                    leading: league.logo.isEmpty
                        ? const CircleAvatar(child: Icon(Icons.sports_soccer))
                        : CircleAvatar(
                            backgroundImage: NetworkImage(league.logo),
                          ),
                    title: Text(league.name),
                    subtitle: Text('${league.country} - ${league.type}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeagueDetailPage(league: league),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
