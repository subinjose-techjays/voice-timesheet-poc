import 'package:hive/hive.dart';

part 'work_item.g.dart';

@HiveType(typeId: 4)
class WorkItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String description;

  @HiveField(2)
  double? hours;

  @HiveField(3)
  bool hasMaterial;

  @HiveField(4)
  String? materialDescription;

  WorkItem({
    required this.id,
    required this.description,
    this.hours,
    this.hasMaterial = false,
    this.materialDescription,
  });

  factory WorkItem.fromJson(Map<String, dynamic> json) {
    return WorkItem(
      id: json['id'] as String,
      description: json['description'] as String,
      hours: json['hours'] != null ? (json['hours'] as num).toDouble() : null,
      hasMaterial: json['has_material'] as bool? ?? false,
      materialDescription: json['material_description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'hours': hours,
      'has_material': hasMaterial,
      'material_description': materialDescription,
    };
  }

  WorkItem copyWith({
    String? id,
    String? description,
    double? hours,
    bool? hasMaterial,
    String? materialDescription,
  }) {
    return WorkItem(
      id: id ?? this.id,
      description: description ?? this.description,
      hours: hours ?? this.hours,
      hasMaterial: hasMaterial ?? this.hasMaterial,
      materialDescription: materialDescription ?? this.materialDescription,
    );
  }
}
