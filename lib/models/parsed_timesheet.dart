import 'material_item.dart';

class ParsedTimesheet {
  String workDescription;
  double? hours;
  List<MaterialItem> materials;

  ParsedTimesheet({
    required this.workDescription,
    this.hours,
    List<MaterialItem>? materials,
  }) : materials = materials ?? [];

  factory ParsedTimesheet.fromJson(Map<String, dynamic> json) {
    return ParsedTimesheet(
      workDescription: json['work_description'] as String? ?? '',
      hours: json['hours'] != null ? (json['hours'] as num).toDouble() : null,
      materials: json['materials'] != null
          ? (json['materials'] as List)
                .map((m) => MaterialItem.fromJson(m as Map<String, dynamic>))
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'work_description': workDescription,
      'hours': hours,
      'materials': materials.map((m) => m.toJson()).toList(),
    };
  }

  ParsedTimesheet copyWith({
    String? workDescription,
    double? hours,
    List<MaterialItem>? materials,
  }) {
    return ParsedTimesheet(
      workDescription: workDescription ?? this.workDescription,
      hours: hours ?? this.hours,
      materials: materials ?? this.materials,
    );
  }
}
