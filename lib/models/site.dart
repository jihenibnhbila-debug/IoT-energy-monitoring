enum SiteType { home, agriculture, industry }

class Site {
  final String id;
  final String name;
  final SiteType type;
  final String location;

  Site({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
  });

  factory Site.fromMap(Map<String, dynamic> map, String id) {
    return Site(
      id: id,
      name: map['name'] ?? '',
      type: SiteType.values.firstWhere(
        (e) => e.toString() == 'SiteType.${map['type']}',
        orElse: () => SiteType.home,
      ),
      location: map['location'] ?? '',
    );
  }
}
