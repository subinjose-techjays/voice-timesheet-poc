import 'package:hive/hive.dart';

part 'customer_contact.g.dart';

@HiveType(typeId: 6)
class CustomerContact extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String? phone;

  @HiveField(2)
  String? email;

  @HiveField(3)
  String? role;

  @HiveField(4)
  bool isPrimary;

  CustomerContact({
    required this.name,
    this.phone,
    this.email,
    this.role,
    this.isPrimary = false,
  });

  factory CustomerContact.fromJson(Map<String, dynamic> json) {
    return CustomerContact(
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'is_primary': isPrimary,
    };
  }

  CustomerContact copyWith({
    String? name,
    String? phone,
    String? email,
    String? role,
    bool? isPrimary,
  }) {
    return CustomerContact(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}
