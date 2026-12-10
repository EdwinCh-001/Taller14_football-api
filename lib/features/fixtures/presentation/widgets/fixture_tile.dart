import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/fixture.dart';
import 'fixture_score.dart';
import 'fixture_status.dart';

class FixtureTile extends StatelessWidget {
  const FixtureTile({super.key, required this.fixture, required this.onTap});

  final Fixture fixture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final live = fixture.status == 'IN_PLAY' || fixture.status == 'PAUSED';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: live
                          ? const Color(0xFFE7F6ED)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (live) ...[
                          const Icon(
                            Icons.circle,
                            color: Color(0xFF16834A),
                            size: 8,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          fixtureStatusLabel(fixture.status),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: live
                                ? const Color(0xFF12683A)
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (fixture.elapsed != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            "${fixture.elapsed}'",
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: const Color(0xFF12683A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    DateFormat('HH:mm').format(fixture.date.toLocal()),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _TeamPanel(
                      label: 'LOCAL',
                      name: fixture.homeTeamName,
                      logo: fixture.homeTeamLogo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 90,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(
                        alpha: 0.62,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'MARCADOR',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            fixtureScore(
                              homeGoals: fixture.homeGoals,
                              awayGoals: fixture.awayGoals,
                            ),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TeamPanel(
                      label: 'VISITANTE',
                      name: fixture.awayTeamName,
                      logo: fixture.awayTeamLogo,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamPanel extends StatelessWidget {
  const _TeamPanel({
    required this.label,
    required this.name,
    required this.logo,
  });

  final String label;
  final String name;
  final String logo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 9),
        _TeamLogo(url: logo, name: name),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TeamLogo extends StatelessWidget {
  const _TeamLogo({required this.url, required this.name});

  final String url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: 21,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );

    if (url.isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        url,
        width: 42,
        height: 42,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
