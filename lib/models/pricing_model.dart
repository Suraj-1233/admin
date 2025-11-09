class PricingModel {
  String id;
  String serviceId;
  String itemId;
  double price;

  PricingModel({
    required this.id,
    required this.serviceId,
    required this.itemId,
    required this.price,
  });

  factory PricingModel.fromJson(Map<String, dynamic> j) {
    return PricingModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      serviceId: (j['serviceId'] ?? j['service'] ?? '').toString(),
      itemId: (j['itemId'] ?? j['item'] ?? '').toString(),
      price: (j['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) '_id': id,
    'serviceId': serviceId,
    'itemId': itemId,
    'price': price,
  };
}
