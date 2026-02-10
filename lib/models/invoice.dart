import 'package:hive/hive.dart';

part 'invoice.g.dart';

// Note: InvoiceLineItem is not a HiveObject, used for display purposes only
class InvoiceLineItem {
  final String category;
  final DateTime date;
  final String techInitials;
  final String description;
  final double laborAmount;
  final double? materialsAmount;

  const InvoiceLineItem({
    required this.category,
    required this.date,
    required this.techInitials,
    required this.description,
    required this.laborAmount,
    this.materialsAmount,
  });

  factory InvoiceLineItem.fromJson(Map<String, dynamic> json) {
    return InvoiceLineItem(
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      techInitials: json['tech_initials'] as String,
      description: json['description'] as String,
      laborAmount: (json['labor_amount'] as num).toDouble(),
      materialsAmount: json['materials_amount'] != null
          ? (json['materials_amount'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'date': date.toIso8601String(),
      'tech_initials': techInitials,
      'description': description,
      'labor_amount': laborAmount,
      'materials_amount': materialsAmount,
    };
  }

  double get totalAmount => laborAmount + (materialsAmount ?? 0);
}

@HiveType(typeId: 9)
class Invoice extends HiveObject {
  @HiveField(0)
  String invoiceNumber;

  @HiveField(1)
  String serviceOrderNumber;

  @HiveField(2)
  String billToName;

  @HiveField(3)
  String? billToAddress;

  @HiveField(4)
  String jobAddress;

  @HiveField(5)
  DateTime invoiceDate;

  @HiveField(6)
  DateTime? dueDate;

  @HiveField(7)
  double totalAmount;

  @HiveField(8)
  double paidAmount;

  @HiveField(9)
  bool isPaid;

  @HiveField(10)
  String? contactPhone;

  @HiveField(11)
  String? contactEmail;

  Invoice({
    required this.invoiceNumber,
    required this.serviceOrderNumber,
    required this.billToName,
    this.billToAddress,
    required this.jobAddress,
    required this.invoiceDate,
    this.dueDate,
    required this.totalAmount,
    this.paidAmount = 0,
    this.isPaid = false,
    this.contactPhone,
    this.contactEmail,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      invoiceNumber: json['invoice_number'] as String,
      serviceOrderNumber: json['service_order_number'] as String,
      billToName: json['bill_to_name'] as String,
      billToAddress: json['bill_to_address'] as String?,
      jobAddress: json['job_address'] as String,
      invoiceDate: DateTime.parse(json['invoice_date'] as String),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      totalAmount: (json['total_amount'] as num).toDouble(),
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      isPaid: json['is_paid'] as bool? ?? false,
      contactPhone: json['contact_phone'] as String?,
      contactEmail: json['contact_email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_number': invoiceNumber,
      'service_order_number': serviceOrderNumber,
      'bill_to_name': billToName,
      'bill_to_address': billToAddress,
      'job_address': jobAddress,
      'invoice_date': invoiceDate.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'is_paid': isPaid,
      'contact_phone': contactPhone,
      'contact_email': contactEmail,
    };
  }

  double get balanceDue => totalAmount - paidAmount;

  Invoice copyWith({
    String? invoiceNumber,
    String? serviceOrderNumber,
    String? billToName,
    String? billToAddress,
    String? jobAddress,
    DateTime? invoiceDate,
    DateTime? dueDate,
    double? totalAmount,
    double? paidAmount,
    bool? isPaid,
    String? contactPhone,
    String? contactEmail,
  }) {
    return Invoice(
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      serviceOrderNumber: serviceOrderNumber ?? this.serviceOrderNumber,
      billToName: billToName ?? this.billToName,
      billToAddress: billToAddress ?? this.billToAddress,
      jobAddress: jobAddress ?? this.jobAddress,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: dueDate ?? this.dueDate,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      isPaid: isPaid ?? this.isPaid,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
    );
  }
}
