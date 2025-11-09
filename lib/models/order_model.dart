// lib/models/order_model.dart

class OrderModel {
  final String id;
  final String userId;
  final AddressSnapshot? addressSnapshot; // ✅ was String
  final List<OrderItem> items;
  final String? pickupDate;
  final String? deliveryDate;
  final String status;
  final double totalAmount;
  final String? note;
  final String? addressId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? previousStatus;

  OrderModel({
    required this.id,
    required this.userId,
    required this.addressSnapshot,
    required this.items,
    required this.pickupDate,
    required this.deliveryDate,
    required this.status,
    required this.totalAmount,
    required this.note,
    required this.addressId,
    required this.createdAt,
    required this.updatedAt,
    this.previousStatus,
  });
  String get customerName => addressSnapshot?.fullName ?? 'Unknown Customer';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      addressSnapshot: json['addressSnapshot'] != null
          ? AddressSnapshot.fromJson(json['addressSnapshot'])
          : null,
      items: (json['services'] as List<dynamic>?) // ✅ backend uses 'services'
          ?.map((i) => OrderItem.fromJson(i))
          .toList() ??
          [],
      pickupDate: json['pickupDate'],
      deliveryDate: json['deliveryDate'],
      status: json['status'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      note: json['note'],
      addressId: json['pickupAddressId'] ?? json['addressId'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      previousStatus: json['previousStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'addressSnapshot': addressSnapshot?.toJson(),
      'services': items.map((i) => i.toJson()).toList(),
      'pickupDate': pickupDate,
      'deliveryDate': deliveryDate,
      'customerName': customerName,
      'status': status,
      'totalAmount': totalAmount,
      'note': note,
      'pickupAddressId': addressId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'previousStatus': previousStatus,
    };
  }

  OrderModel copyWith({
    String? status,
    String? previousStatus,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      addressSnapshot: addressSnapshot,
      items: items,
      pickupDate: pickupDate,
      deliveryDate: deliveryDate,
      status: status ?? this.status,
      totalAmount: totalAmount,
      note: note,
      addressId: addressId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      previousStatus: previousStatus ?? this.previousStatus,
    );
  }
}

class AddressSnapshot {
  final String? fullName;
  final String? mobileNumber;
  final String? flatBuilding;
  final String? areaStreet;
  final String? city;
  final String? pincode;
  final String? label;
  final bool? isDefault;

  AddressSnapshot({
    this.fullName,
    this.mobileNumber,
    this.flatBuilding,
    this.areaStreet,
    this.city,
    this.pincode,
    this.label,
    this.isDefault,
  });

  factory AddressSnapshot.fromJson(Map<String, dynamic> json) {
    return AddressSnapshot(
      fullName: json['fullName'],
      mobileNumber: json['mobileNumber'],
      flatBuilding: json['flatBuilding'],
      areaStreet: json['areaStreet'],
      city: json['city'],
      pincode: json['pincode'],
      label: json['label'],
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'flatBuilding': flatBuilding,
      'areaStreet': areaStreet,
      'city': city,
      'pincode': pincode,
      'label': label,
      'isDefault': isDefault,
    };
  }
}

class OrderItem {
  final String? itemId;
  final String? name;
  final int? quantity;
  final List<ServiceDetail>? services; // ✅ changed from String to List<ServiceDetail>

  OrderItem({
    this.itemId,
    this.name,
    this.quantity,
    this.services,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      itemId: json['itemId'],
      name: json['name'],
      quantity: json['quantity'],
      services: (json['services'] as List<dynamic>?)
          ?.map((s) => ServiceDetail.fromJson(s))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'name': name,
      'quantity': quantity,
      'services': services?.map((s) => s.toJson()).toList(),
    };
  }
}

class ServiceDetail {
  final String? serviceId;
  final String? serviceName;
  final double? price;

  ServiceDetail({this.serviceId, this.serviceName, this.price});

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    return ServiceDetail(
      serviceId: json['serviceId'],
      serviceName: json['serviceName'],
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'price': price,
    };
  }
}
