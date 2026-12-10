import '../../domain/entities/league.dart';

class LeagueModel {
  const LeagueModel({
    required this.id,
    required this.name,
    required this.country,
    required this.type,
    required this.logo,
    required this.flag,
  });

  final int id;
  final String name;
  final String country;
  final String type;
  final String logo;
  final String? flag;

  factory LeagueModel.fromJson(Map<String, dynamic> json) {
    final league = json['league'] as Map<String, dynamic>? ?? {};
    final country = json['country'] as Map<String, dynamic>? ?? {};

    return LeagueModel(
      id: (league['id'] as num?)?.toInt() ?? 0,
      name: league['name']?.toString() ?? 'Liga desconocida',
      country: country['name']?.toString() ?? 'Pais desconocido',
      type: league['type']?.toString() ?? 'Desconocido',
      logo: league['logo']?.toString() ?? '',
      flag: country['flag']?.toString(),
    );
  }

  League toEntity() {
    return League(
      id: id,
      name: name,
      country: country,
      type: type,
      logo: logo,
      flag: flag,
    );
  }
}
