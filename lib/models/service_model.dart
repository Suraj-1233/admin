class ServiceModel {
  String id;
  String name;
  String description;
  String? iconUrl;
  bool active;

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    this.iconUrl,
    this.active = true,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> j) {
    return ServiceModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      iconUrl: j['iconUrl'] ?? j['icon'] ?? null,
      active: j['active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) '_id': id,
    'name': name,
    'description': description,
    'iconUrl': iconUrl,
    'active': active,
  };
}
