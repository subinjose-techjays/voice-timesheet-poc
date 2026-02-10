import 'package:hive/hive.dart';

part 'material_item.g.dart';

@HiveType(typeId: 0)
class MaterialItem extends HiveObject {
  @HiveField(0)
  String item;

  @HiveField(1)
  double? cost;

  @HiveField(2)
  String? vendor;

  MaterialItem({required this.item, this.cost, this.vendor});

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      item: json['item'] as String,
      cost: json['cost'] != null ? (json['cost'] as num).toDouble() : null,
      vendor: json['vendor'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'item': item, 'cost': cost, 'vendor': vendor};
  }

  MaterialItem copyWith({String? item, double? cost, String? vendor}) {
    return MaterialItem(
      item: item ?? this.item,
      cost: cost ?? this.cost,
      vendor: vendor ?? this.vendor,
    );
  }
}
