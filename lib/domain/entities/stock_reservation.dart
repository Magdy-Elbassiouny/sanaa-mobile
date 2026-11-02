enum ReservationStatus {
  active,
  released,
  consumed;

  String localized(bool isArabic) {
    switch (this) {
      case ReservationStatus.active:
        return isArabic ? 'محجوز' : 'Reserved';
      case ReservationStatus.released:
        return isArabic ? 'محرر' : 'Released';
      case ReservationStatus.consumed:
        return isArabic ? 'منصرف للتشغيل' : 'Consumed';
    }
  }

  static ReservationStatus fromString(String val) {
    return ReservationStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => ReservationStatus.active,
    );
  }
}

/// Represents inventory stock reserved for an approved workshop sales order.
class StockReservation {
  final String id;
  final String orderId;
  final String materialId;
  final double reservedQuantity;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StockReservation({
    required this.id,
    required this.orderId,
    required this.materialId,
    required this.reservedQuantity,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == ReservationStatus.active;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'material_id': materialId,
      'reserved_quantity': reservedQuantity,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory StockReservation.fromMap(Map<String, dynamic> map) {
    return StockReservation(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      materialId: map['material_id'] as String,
      reservedQuantity: (map['reserved_quantity'] as num).toDouble(),
      status: ReservationStatus.fromString(map['status'] as String? ?? 'active'),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
