import 'customer.dart';
import 'money.dart';
import 'product.dart';

enum OrderStatus {
  draft,
  confirmed,
  inProduction,
  readyForDelivery,
  delivered,
  cancelled;

  String localized(bool isArabic) {
    switch (this) {
      case OrderStatus.draft:
        return isArabic ? 'مسودة' : 'Draft';
      case OrderStatus.confirmed:
        return isArabic ? 'مؤكد' : 'Confirmed';
      case OrderStatus.inProduction:
        return isArabic ? 'قيد التصنيع' : 'In Production';
      case OrderStatus.readyForDelivery:
        return isArabic ? 'جاهز للتسليم' : 'Ready';
      case OrderStatus.delivered:
        return isArabic ? 'تم التسليم' : 'Delivered';
      case OrderStatus.cancelled:
        return isArabic ? 'ملغي' : 'Cancelled';
    }
  }

  static OrderStatus fromString(String val) {
    return OrderStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => OrderStatus.confirmed,
    );
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;
  final Money unitPrice;
  final String? customizationNotes;
  final Product? product;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.customizationNotes,
    this.product,
  });

  Money get subtotal => unitPrice * quantity;
  double get subtotalEgp => subtotal.inEgp;
  double get unitPriceEgp => unitPrice.inEgp;
}

class SalesOrder {
  final String id;
  final String orderNumber;
  final String customerId;
  final Money totalAmount;
  final Money advancePayment;
  final Money remainingBalance;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime promisedDeliveryDate;
  final String? notes;
  final Customer? customer;
  final List<OrderItem> items;

  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.totalAmount,
    required this.advancePayment,
    required this.remainingBalance,
    required this.status,
    required this.orderDate,
    required this.promisedDeliveryDate,
    this.notes,
    this.customer,
    this.items = const [],
  });

  double get totalAmountEgp => totalAmount.inEgp;
  double get advancePaymentEgp => advancePayment.inEgp;
  double get remainingBalanceEgp => remainingBalance.inEgp;

  bool get isInProduction => status == OrderStatus.inProduction;
  bool get isReady => status == OrderStatus.readyForDelivery;
  bool get isDelivered => status == OrderStatus.delivered;
  bool get isDelayed =>
      status != OrderStatus.delivered &&
      status != OrderStatus.cancelled &&
      promisedDeliveryDate.isBefore(DateTime.now());
}
