class Customer {
  final String id;
  final String name;
  final String phone;
  final String city;
  final String address;
  final String customerType;
  final DateTime createdAt;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.address,
    required this.customerType,
    required this.createdAt,
  });
}
