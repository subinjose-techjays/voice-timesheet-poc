import 'package:hive/hive.dart';
import 'material_item.dart';
import 'receipt.dart';

part 'parsed_timesheet.g.dart';

@HiveType(typeId: 2)
class ParsedTimesheet extends HiveObject {
  @HiveField(0)
  String workDescription;

  @HiveField(1)
  double? hours;

  @HiveField(2)
  List<MaterialItem> materials;

  @HiveField(3)
  List<Receipt> receipts;

  ParsedTimesheet({
    required this.workDescription,
    this.hours,
    List<MaterialItem>? materials,
    List<Receipt>? receipts,
  })  : materials = materials ?? [],
        receipts = receipts ?? [];

  factory ParsedTimesheet.fromJson(Map<String, dynamic> json) {
    return ParsedTimesheet(
      workDescription: json['work_description'] as String? ?? '',
      hours: json['hours'] != null ? (json['hours'] as num).toDouble() : null,
      materials: json['materials'] != null
          ? (json['materials'] as List)
              .map((m) => MaterialItem.fromJson(m as Map<String, dynamic>))
              .toList()
          : [],
      receipts: json['receipts'] != null
          ? (json['receipts'] as List)
              .map((r) => Receipt.fromJson(r as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'work_description': workDescription,
      'hours': hours,
      'materials': materials.map((m) => m.toJson()).toList(),
      'receipts': receipts.map((r) => r.toJson()).toList(),
    };
  }

  ParsedTimesheet copyWith({
    String? workDescription,
    double? hours,
    List<MaterialItem>? materials,
    List<Receipt>? receipts,
  }) {
    return ParsedTimesheet(
      workDescription: workDescription ?? this.workDescription,
      hours: hours ?? this.hours,
      materials: materials ?? this.materials,
      receipts: receipts ?? this.receipts,
    );
  }
}
