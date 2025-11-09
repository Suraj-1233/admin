class ItemModel {
  String id;
  String name;
  String description;
  bool active;

  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    this.active = true,
  });

  factory ItemModel.fromJson(Map<String, dynamic> j) {
    return ItemModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      active: j['active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) '_id': id,
    'name': name,
    'description': description,
    'active': active,
  };
}
