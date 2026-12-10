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
    final area = json['area'] as Map<String, dynamic>? ?? {};

    return LeagueModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Competición desconocida',
      country: area['name']?.toString() ?? 'País desconocido',
      type: json['type']?.toString() ?? 'Desconocido',
      logo: json['emblem']?.toString() ?? '',
      flag: area['flag']?.toString(),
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
