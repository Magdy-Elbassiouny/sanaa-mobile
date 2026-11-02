/// A material merchant or industrial vendor in the Damietta / Dakahlia furniture cluster.
class Supplier {
  final String id;
  final String name;
  final String nameAr;
  final String contactPerson;
  final String phone;
  final String? email;
  final String address;
  final String materialsSupplied; // Category or materials codes description
  final double rating;
  final DateTime createdAt;

  const Supplier({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.contactPerson,
    required this.phone,
    this.email,
    required this.address,
    required this.materialsSupplied,
    this.rating = 4.5,
    required this.createdAt,
  });

  String localizedName(bool isArabic) => isArabic ? nameAr : name;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
      'materials_supplied': materialsSupplied,
      'rating': rating,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'] as String,
      name: map['name'] as String,
      nameAr: map['name_ar'] as String? ?? map['name'] as String,
      contactPerson: map['contact_person'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      address: map['address'] as String,
      materialsSupplied: map['materials_supplied'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
