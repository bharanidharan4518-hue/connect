import 'dart:convert';

enum UserRole { farmer, buyer }

class ConnectUser {
  const ConnectUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.village,
    required this.district,
    required this.pickupLocation,
    required this.passwordSalt,
    required this.passwordHash,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String village;
  final String district;
  final String pickupLocation;
  final String passwordSalt;
  final String passwordHash;

  ConnectUser copyWith({
    String? name,
    String? phone,
    String? village,
    String? district,
    String? pickupLocation,
  }) => ConnectUser(
    id: id,
    name: name ?? this.name,
    email: email,
    phone: phone ?? this.phone,
    role: role,
    village: village ?? this.village,
    district: district ?? this.district,
    pickupLocation: pickupLocation ?? this.pickupLocation,
    passwordSalt: passwordSalt,
    passwordHash: passwordHash,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'role': role.name,
    'village': village,
    'district': district,
    'pickupLocation': pickupLocation,
    'passwordSalt': passwordSalt,
    'passwordHash': passwordHash,
  };

  factory ConnectUser.fromJson(Map<String, dynamic> json) => ConnectUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    role: UserRole.values.byName(json['role'] as String),
    village: json['village'] as String,
    district: json['district'] as String,
    pickupLocation: json['pickupLocation'] as String,
    passwordSalt: json['passwordSalt'] as String,
    passwordHash: json['passwordHash'] as String,
  );
}

class Produce {
  const Produce({
    required this.id,
    required this.farmerId,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.village,
    required this.district,
    required this.pickupLocation,
    required this.imageData,
    required this.updatedAt,
  });

  final String id;
  final String farmerId;
  final String name;
  final String category;
  final String description;
  final double price;
  final double quantity;
  final String unit;
  final String village;
  final String district;
  final String pickupLocation;
  final String? imageData;
  final DateTime updatedAt;

  Produce copyWith({
    String? name,
    String? category,
    String? description,
    double? price,
    double? quantity,
    String? unit,
    String? village,
    String? district,
    String? pickupLocation,
    String? imageData,
    bool clearImage = false,
    DateTime? updatedAt,
  }) => Produce(
    id: id,
    farmerId: farmerId,
    name: name ?? this.name,
    category: category ?? this.category,
    description: description ?? this.description,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    village: village ?? this.village,
    district: district ?? this.district,
    pickupLocation: pickupLocation ?? this.pickupLocation,
    imageData: clearImage ? null : imageData ?? this.imageData,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'farmerId': farmerId,
    'name': name,
    'category': category,
    'description': description,
    'price': price,
    'quantity': quantity,
    'unit': unit,
    'village': village,
    'district': district,
    'pickupLocation': pickupLocation,
    'imageData': imageData,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Produce.fromJson(Map<String, dynamic> json) => Produce(
    id: json['id'] as String,
    farmerId: json['farmerId'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    description: json['description'] as String,
    price: (json['price'] as num).toDouble(),
    quantity: (json['quantity'] as num).toDouble(),
    unit: json['unit'] as String,
    village: json['village'] as String,
    district: json['district'] as String,
    pickupLocation: json['pickupLocation'] as String,
    imageData: json['imageData'] as String?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

class BuyerEnquiry {
  const BuyerEnquiry({
    required this.id,
    required this.produceId,
    required this.produceName,
    required this.farmerId,
    required this.buyerId,
    required this.quantity,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String produceId;
  final String produceName;
  final String farmerId;
  final String buyerId;
  final double quantity;
  final String message;
  final String status;
  final DateTime createdAt;

  BuyerEnquiry copyWith({String? status}) => BuyerEnquiry(
    id: id,
    produceId: produceId,
    produceName: produceName,
    farmerId: farmerId,
    buyerId: buyerId,
    quantity: quantity,
    message: message,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'produceId': produceId,
    'produceName': produceName,
    'farmerId': farmerId,
    'buyerId': buyerId,
    'quantity': quantity,
    'message': message,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BuyerEnquiry.fromJson(Map<String, dynamic> json) => BuyerEnquiry(
    id: json['id'] as String,
    produceId: json['produceId'] as String,
    produceName: json['produceName'] as String,
    farmerId: json['farmerId'] as String,
    buyerId: json['buyerId'] as String,
    quantity: (json['quantity'] as num).toDouble(),
    message: json['message'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class ConnectNotification {
  const ConnectNotification({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String recipientId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  ConnectNotification copyWith({bool? isRead}) => ConnectNotification(
    id: id,
    recipientId: recipientId,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'recipientId': recipientId,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
  };

  factory ConnectNotification.fromJson(Map<String, dynamic> json) =>
      ConnectNotification(
        id: json['id'] as String,
        recipientId: json['recipientId'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isRead: json['isRead'] as bool,
      );
}

class ConnectData {
  ConnectData({
    List<ConnectUser>? users,
    List<Produce>? produce,
    List<BuyerEnquiry>? enquiries,
    List<ConnectNotification>? notifications,
    this.currentUserId,
    this.onboardingComplete = false,
    this.darkMode = false,
  }) : users = users ?? [],
       produce = produce ?? [],
       enquiries = enquiries ?? [],
       notifications = notifications ?? [];

  final List<ConnectUser> users;
  final List<Produce> produce;
  final List<BuyerEnquiry> enquiries;
  final List<ConnectNotification> notifications;
  String? currentUserId;
  bool onboardingComplete;
  bool darkMode;

  String encode() => jsonEncode({
    'users': users.map((item) => item.toJson()).toList(),
    'produce': produce.map((item) => item.toJson()).toList(),
    'enquiries': enquiries.map((item) => item.toJson()).toList(),
    'notifications': notifications.map((item) => item.toJson()).toList(),
    'currentUserId': currentUserId,
    'onboardingComplete': onboardingComplete,
    'darkMode': darkMode,
  });

  factory ConnectData.decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return ConnectData(
      users: (json['users'] as List<dynamic>? ?? [])
          .map((item) => ConnectUser.fromJson(item as Map<String, dynamic>))
          .toList(),
      produce: (json['produce'] as List<dynamic>? ?? [])
          .map((item) => Produce.fromJson(item as Map<String, dynamic>))
          .toList(),
      enquiries: (json['enquiries'] as List<dynamic>? ?? [])
          .map((item) => BuyerEnquiry.fromJson(item as Map<String, dynamic>))
          .toList(),
      notifications: (json['notifications'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                ConnectNotification.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      currentUserId: json['currentUserId'] as String?,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      darkMode: json['darkMode'] as bool? ?? false,
    );
  }
}
