import 'package:material_ui/material_ui.dart';

import '../../domain/entities/fixture.dart';
import 'fixture_score.dart';

class FixtureTile extends StatelessWidget {
  const FixtureTile({super.key, required this.fixture, required this.onTap});

  final Fixture fixture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: _TeamLogo(
          url: fixture.homeTeamLogo,
          name: fixture.homeTeamName,
        ),
        title: Text(
          '${fixture.homeTeamName}\n${fixture.awayTeamName}',
          textAlign: TextAlign.center,
        ),
        subtitle: Text(fixture.status, textAlign: TextAlign.center),
        trailing: Text(
          fixtureScore(
            homeGoals: fixture.homeGoals,
            awayGoals: fixture.awayGoals,
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _TeamLogo extends StatelessWidget {
  const _TeamLogo({required this.url, required this.name});

  final String url;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return CircleAvatar(
        radius: 18,
        child: Text(name.isEmpty ? '?' : name[0]),
      );
    }

    return ClipOval(
      child: Image.network(
        url,
        width: 36,
        height: 36,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            CircleAvatar(child: Text(name.isEmpty ? '?' : name[0])),
      ),
    );
  }
}
