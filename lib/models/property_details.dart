import 'package:hive/hive.dart';

part 'property_details.g.dart';

@HiveType(typeId: 7)
class PropertyDetails extends HiveObject {
  @HiveField(0)
  String address;

  @HiveField(1)
  String? unitNumber;

  @HiveField(2)
  String? propertyType;

  @HiveField(3)
  double? maintenanceLimit;

  @HiveField(4)
  String? accessCode;

  @HiveField(5)
  String? gateCode;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  bool isOccupied;

  PropertyDetails({
    required this.address,
    this.unitNumber,
    this.propertyType,
    this.maintenanceLimit,
    this.accessCode,
    this.gateCode,
    this.notes,
    this.isOccupied = true,
  });

  factory PropertyDetails.fromJson(Map<String, dynamic> json) {
    return PropertyDetails(
      address: json['address'] as String,
      unitNumber: json['unit_number'] as String?,
      propertyType: json['property_type'] as String?,
      maintenanceLimit: json['maintenance_limit'] != null
          ? (json['maintenance_limit'] as num).toDouble()
          : null,
      accessCode: json['access_code'] as String?,
      gateCode: json['gate_code'] as String?,
      notes: json['notes'] as String?,
      isOccupied: json['is_occupied'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'unit_number': unitNumber,
      'property_type': propertyType,
      'maintenance_limit': maintenanceLimit,
      'access_code': accessCode,
      'gate_code': gateCode,
      'notes': notes,
      'is_occupied': isOccupied,
    };
  }

  PropertyDetails copyWith({
    String? address,
    String? unitNumber,
    String? propertyType,
    double? maintenanceLimit,
    String? accessCode,
    String? gateCode,
    String? notes,
    bool? isOccupied,
  }) {
    return PropertyDetails(
      address: address ?? this.address,
      unitNumber: unitNumber ?? this.unitNumber,
      propertyType: propertyType ?? this.propertyType,
      maintenanceLimit: maintenanceLimit ?? this.maintenanceLimit,
      accessCode: accessCode ?? this.accessCode,
      gateCode: gateCode ?? this.gateCode,
      notes: notes ?? this.notes,
      isOccupied: isOccupied ?? this.isOccupied,
    );
  }

  String get fullAddress {
    if (unitNumber != null && unitNumber!.isNotEmpty) {
      return '$address, Unit $unitNumber';
    }
    return address;
  }
}
