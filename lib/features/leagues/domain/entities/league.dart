class League {
  const League({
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
}
