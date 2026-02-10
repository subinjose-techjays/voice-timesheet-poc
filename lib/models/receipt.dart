import 'package:hive/hive.dart';

part 'receipt.g.dart';

@HiveType(typeId: 1)
class Receipt extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String imagePath;

  @HiveField(2)
  double? amount;

  @HiveField(3)
  String? vendor;

  @HiveField(4)
  DateTime capturedAt;

  Receipt({
    required this.id,
    required this.imagePath,
    this.amount,
    this.vendor,
    required this.capturedAt,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'] as String,
      imagePath: json['image_path'] as String,
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : null,
      vendor: json['vendor'] as String?,
      capturedAt: DateTime.parse(json['captured_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'amount': amount,
      'vendor': vendor,
      'captured_at': capturedAt.toIso8601String(),
    };
  }

  Receipt copyWith({
    String? id,
    String? imagePath,
    double? amount,
    String? vendor,
    DateTime? capturedAt,
  }) {
    return Receipt(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      amount: amount ?? this.amount,
      vendor: vendor ?? this.vendor,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }
}
