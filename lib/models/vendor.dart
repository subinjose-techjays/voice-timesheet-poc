import 'package:hive/hive.dart';

part 'vendor.g.dart';

@HiveType(typeId: 5)
class Vendor extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String? address;

  @HiveField(2)
  String? phone;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? website;

  Vendor({
    required this.name,
    this.address,
    this.phone,
    this.email,
    this.website,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      name: json['name'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'website': website,
    };
  }

  Vendor copyWith({
    String? name,
    String? address,
    String? phone,
    String? email,
    String? website,
  }) {
    return Vendor(
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
    );
  }
}
