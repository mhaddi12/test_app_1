// Main response model
class OrderResponse {
  int statusCode;
  OrderData data;
  String message;
  bool success;

  OrderResponse({
    required this.statusCode,
    required this.data,
    required this.message,
    required this.success,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      statusCode: json['statusCode'] as int,
      data: OrderData.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
      success: json['success'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'data': data.toJson(),
      'message': message,
      'success': success,
    };
  }
}

// Data model containing startedOrder and currentOrders
class OrderData {
  dynamic startedOrder; // Can be null
  List<CurrentOrder> currentOrders;
  bool hasStartedOrder;

  OrderData({
    this.startedOrder,
    required this.currentOrders,
    required this.hasStartedOrder,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    var currentOrdersList = <CurrentOrder>[];
    
    // Safely parse currentOrders
    if (json['currentOrders'] != null) {
      try {
        currentOrdersList = (json['currentOrders'] as List<dynamic>)
            .map((e) => CurrentOrder.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('Error parsing currentOrders: $e');
        // Return empty list on error
      }
    }
    
    return OrderData(
      startedOrder: json['startedOrder'], // Keep as dynamic to handle different types
      currentOrders: currentOrdersList,
      hasStartedOrder: json['hasStartedOrder'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startedOrder': startedOrder,
      'currentOrders': currentOrders.map((e) => e.toJson()).toList(),
      'hasStartedOrder': hasStartedOrder,
    };
  }
}

// CurrentOrder model
class CurrentOrder {
  Location location;
  String? locationString; // For when location is provided as string
  String id;
  String duration;
  String orderNumber;
  Client client;
  Agent agent;
  String admin;
  dynamic commercialist; // Can be null
  Rider rider;
  List<ProductItem> products;
  String status;
  int totalAmount;
  String paymentMethod;
  String notes;
  String bookedVia;
  int distanceInKm;
  int travelTimeInMinutes;
  String cancelReason;
  List<StatusHistory> statusHistory;
  List<dynamic> returns; // Empty in the provided JSON
  String createdAt;
  String updatedAt;
  int v;

  CurrentOrder({
    required this.location,
    this.locationString,
    required this.id,
    required this.duration,
    required this.orderNumber,
    required this.client,
    required this.agent,
    required this.admin,
    this.commercialist,
    required this.rider,
    required this.products,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    required this.notes,
    required this.bookedVia,
    required this.distanceInKm,
    required this.travelTimeInMinutes,
    required this.cancelReason,
    required this.statusHistory,
    required this.returns,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory CurrentOrder.fromJson(Map<String, dynamic> json) {
    // Handle location field - it can be either a string or a Location object
    Location locationObj;
    String? locationStr;
    
    if (json['location'] is String) {
      // If location is a string, store it and create a default Location object
      locationStr = json['location'] as String;
      locationObj = Location(latitude: 0.0, longitude: 0.0);
    } else if (json['location'] is Map<String, dynamic>) {
      locationObj = Location.fromJson(json['location'] as Map<String, dynamic>);
      locationStr = null;
    } else {
      // Fallback to default location
      locationObj = Location(latitude: 0.0, longitude: 0.0);
      locationStr = null;
    }

    return CurrentOrder(
      location: locationObj,
      locationString: locationStr,
      id: json['_id']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      client: json['client'] != null 
        ? Client.fromJson(json['client'] as Map<String, dynamic>) 
        : Client.empty(),
      agent: json['agent'] != null 
        ? Agent.fromJson(json['agent'] as Map<String, dynamic>) 
        : Agent.empty(),
      admin: json['admin']?.toString() ?? '',
      commercialist: json['commercialist'],
      rider: json['rider'] != null 
        ? Rider.fromJson(json['rider'] as Map<String, dynamic>) 
        : Rider.empty(),
      products: json['products'] != null 
        ? (json['products'] as List<dynamic>)
            .where((e) => e != null && e is Map<String, dynamic>)
            .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
            .toList()
        : <ProductItem>[],
      status: json['status']?.toString() ?? 'Unknown',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      paymentMethod: json['paymentMethod']?.toString() ?? 'Unknown',
      notes: json['notes']?.toString() ?? '',
      bookedVia: json['bookedVia']?.toString() ?? '',
      distanceInKm: (json['distanceInKm'] as num?)?.toInt() ?? 0,
      travelTimeInMinutes: (json['travelTimeInMinutes'] as num?)?.toInt() ?? 0,
      cancelReason: json['cancelReason']?.toString() ?? '',
      statusHistory: json['statusHistory'] != null
        ? (json['statusHistory'] as List<dynamic>)
            .where((e) => e != null && e is Map<String, dynamic>)
            .map((e) => StatusHistory.fromJson(e as Map<String, dynamic>))
            .toList()
        : <StatusHistory>[],
      returns: json['returns'] != null ? json['returns'] as List<dynamic> : <dynamic>[],
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      v: (json['__v'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': locationString ?? location.toJson(), // Use string location if available, otherwise use Location object
      '_id': id,
      'duration': duration,
      'orderNumber': orderNumber,
      'client': client.toJson(),
      'agent': agent.toJson(),
      'admin': admin,
      'commercialist': commercialist,
      'rider': rider.toJson(),
      'products': products.map((e) => e.toJson()).toList(),
      'status': status,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'notes': notes,
      'bookedVia': bookedVia,
      'distanceInKm': distanceInKm,
      'travelTimeInMinutes': travelTimeInMinutes,
      'cancelReason': cancelReason,
      'statusHistory': statusHistory.map((e) => e.toJson()).toList(),
      'returns': returns,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

// Location model
class Location {
  double latitude;
  double longitude;

  Location({
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

// Client model
class Client {
  String id;
  String name;
  List<String> phone;
  String address;
  String city;
  String floor;
  String neighborhood;
  String type;
  String notes;
  Location location;
  String createdBy;
  int missingItems;
  String createdAt;
  String updatedAt;
  int v;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.floor,
    required this.neighborhood,
    required this.type,
    required this.notes,
    required this.location,
    required this.createdBy,
    required this.missingItems,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Client',
      phone: json['phone'] != null ? (json['phone'] as List<dynamic>).cast<String>() : <String>[],
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      floor: json['floor']?.toString() ?? '',
      neighborhood: json['neighborhood']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Individual',
      notes: json['notes']?.toString() ?? '',
      location: json['location'] != null 
        ? Location.fromJson(json['location'] as Map<String, dynamic>) 
        : Location(latitude: 0.0, longitude: 0.0),
      createdBy: json['createdBy']?.toString() ?? '',
      missingItems: (json['missingItems'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      v: (json['__v'] as num?)?.toInt() ?? 0,
    );
  }

  factory Client.empty() {
    return Client(
      id: '',
      name: 'Unknown Client',
      phone: <String>[],
      address: 'No address',
      city: 'Unknown',
      floor: '',
      neighborhood: '',
      type: 'Individual',
      notes: '',
      location: Location(latitude: 0.0, longitude: 0.0),
      createdBy: '',
      missingItems: 0,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      v: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'city': city,
      'floor': floor,
      'neighborhood': neighborhood,
      'type': type,
      'notes': notes,
      'location': location.toJson(),
      'createdBy': createdBy,
      'missingItems': missingItems,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

// Agent model
class Agent {
  String id;
  String username;

  Agent({
    required this.id,
    required this.username,
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['_id']?.toString() ?? '',
      username: json['username']?.toString() ?? 'Unknown Agent',
    );
  }

  factory Agent.empty() {
    return Agent(
      id: '',
      username: 'Unknown Agent',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
    };
  }
}

// Rider model
class Rider {
  String id;
  String username;

  Rider({
    required this.id,
    required this.username,
  });

  factory Rider.fromJson(Map<String, dynamic> json) {
    return Rider(
      id: json['_id']?.toString() ?? '',
      username: json['username']?.toString() ?? 'Unknown Rider',
    );
  }

  factory Rider.empty() {
    return Rider(
      id: '',
      username: 'Unknown Rider',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
    };
  }
}

// ProductItem model
class ProductItem {
  Product product;
  int quantity;
  int price;
  String id;

  ProductItem({
    required this.product,
    required this.quantity,
    required this.price,
    required this.id,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      product: json['product'] != null 
        ? Product.fromJson(json['product'] as Map<String, dynamic>) 
        : Product.empty(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toInt() ?? 0,
      id: json['_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'price': price,
      '_id': id,
    };
  }
}

// Product model
class Product {
  String id;
  String name;
  int price;
  String category;
  String sku;
  List<dynamic> images; // Empty in the provided JSON
  bool returnable;
  bool safetyApproved;
  String createdBy;
  String createdAt;
  String updatedAt;
  int v;
  int calculatedCurrentPrice;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.sku,
    required this.images,
    required this.returnable,
    required this.safetyApproved,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    required this.calculatedCurrentPrice,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Product',
      price: (json['price'] as num?)?.toInt() ?? 0,
      category: json['category']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      images: json['images'] != null ? json['images'] as List<dynamic> : <dynamic>[],
      returnable: json['returnable'] as bool? ?? false,
      safetyApproved: json['safetyApproved'] as bool? ?? false,
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      v: (json['__v'] as num?)?.toInt() ?? 0,
      calculatedCurrentPrice: (json['calculatedCurrentPrice'] as num?)?.toInt() ?? 0,
    );
  }

  factory Product.empty() {
    return Product(
      id: '',
      name: 'Unknown Product',
      price: 0,
      category: '',
      sku: '',
      images: <dynamic>[],
      returnable: false,
      safetyApproved: false,
      createdBy: '',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      v: 0,
      calculatedCurrentPrice: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'price': price,
      'category': category,
      'sku': sku,
      'images': images,
      'returnable': returnable,
      'safetyApproved': safetyApproved,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
      'calculatedCurrentPrice': calculatedCurrentPrice,
    };
  }
}

// StatusHistory model
class StatusHistory {
  String status;
  String timestamp;
  Agent by;
  String id;
  String? statusHistoryModel; // Optional, as it may not always be present

  StatusHistory({
    required this.status,
    required this.timestamp,
    required this.by,
    required this.id,
    this.statusHistoryModel,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      status: json['status']?.toString() ?? 'Unknown',
      timestamp: json['timestamp']?.toString() ?? '',
      by: json['by'] != null 
        ? Agent.fromJson(json['by'] as Map<String, dynamic>) 
        : Agent.empty(),
      id: json['_id']?.toString() ?? '',
      statusHistoryModel: json['statusHistoryModel']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'timestamp': timestamp,
      'by': by.toJson(),
      '_id': id,
      'statusHistoryModel': statusHistoryModel,
    };
  }
}