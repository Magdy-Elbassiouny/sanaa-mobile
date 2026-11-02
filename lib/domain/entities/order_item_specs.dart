import 'dart:convert';

/// Custom furniture manufacturing specifications configured for a specific sales order item.
class OrderItemSpecs {
  final String id;
  final String orderId;
  final String orderItemId;
  final String productModel;
  final double lengthCm;
  final double widthCm;
  final double heightCm;
  final String woodType;
  final String colorFinish;
  final String? fabric;
  final List<String> accessories;
  final int quantity;
  final String? notes;
  final DateTime createdAt;

  const OrderItemSpecs({
    required this.id,
    required this.orderId,
    required this.orderItemId,
    required this.productModel,
    required this.lengthCm,
    required this.widthCm,
    required this.heightCm,
    required this.woodType,
    required this.colorFinish,
    this.fabric,
    this.accessories = const [],
    this.quantity = 1,
    this.notes,
    required this.createdAt,
  });

  /// Surface area of bounding box: 2 * (L*W + L*H + W*H) in cm²
  double get surfaceAreaCm2 =>
      2 * (lengthCm * widthCm + lengthCm * heightCm + widthCm * heightCm);

  /// Approximate upholstered area (top + front): (L*W + L*H) in cm²
  double get upholsteryAreaCm2 => (lengthCm * widthCm + lengthCm * heightCm);

  /// Volume in m³: (L * W * H) / 1,000,000
  double get volumeM3 => (lengthCm * widthCm * heightCm) / 1000000.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'order_item_id': orderItemId,
      'product_model': productModel,
      'length_cm': lengthCm,
      'width_cm': widthCm,
      'height_cm': heightCm,
      'wood_type': woodType,
      'color_finish': colorFinish,
      'fabric': fabric,
      'accessories': jsonEncode(accessories),
      'quantity': quantity,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory OrderItemSpecs.fromMap(Map<String, dynamic> map) {
    List<String> parsedAccessories = [];
    if (map['accessories'] != null) {
      try {
        final decoded = jsonDecode(map['accessories'] as String);
        if (decoded is List) {
          parsedAccessories = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        final raw = map['accessories'].toString();
        if (raw.isNotEmpty) {
          parsedAccessories = raw.split(',').map((s) => s.trim()).toList();
        }
      }
    }

    return OrderItemSpecs(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      orderItemId: map['order_item_id'] as String,
      productModel: map['product_model'] as String,
      lengthCm: (map['length_cm'] as num).toDouble(),
      widthCm: (map['width_cm'] as num).toDouble(),
      heightCm: (map['height_cm'] as num).toDouble(),
      woodType: map['wood_type'] as String,
      colorFinish: map['color_finish'] as String,
      fabric: map['fabric'] as String?,
      accessories: parsedAccessories,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  OrderItemSpecs copyWith({
    String? id,
    String? orderId,
    String? orderItemId,
    String? productModel,
    double? lengthCm,
    double? widthCm,
    double? heightCm,
    String? woodType,
    String? colorFinish,
    String? fabric,
    List<String>? accessories,
    int? quantity,
    String? notes,
    DateTime? createdAt,
  }) {
    return OrderItemSpecs(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      orderItemId: orderItemId ?? this.orderItemId,
      productModel: productModel ?? this.productModel,
      lengthCm: lengthCm ?? this.lengthCm,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      woodType: woodType ?? this.woodType,
      colorFinish: colorFinish ?? this.colorFinish,
      fabric: fabric ?? this.fabric,
      accessories: accessories ?? this.accessories,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
