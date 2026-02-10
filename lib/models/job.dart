import 'package:hive/hive.dart';
import 'parsed_timesheet.dart';
import 'vendor.dart';
import 'customer_contact.dart';
import 'property_details.dart';
import 'work_item.dart';

part 'job.g.dart';

@HiveType(typeId: 3)
class Job extends HiveObject {
  @HiveField(0)
  final String serviceOrderNumber;

  @HiveField(1)
  final String issueTitle;

  @HiveField(2)
  final String address;

  @HiveField(3)
  final String unitNumber;

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  ParsedTimesheet? timesheet;

  @HiveField(6)
  DateTime? completedAt;

  @HiveField(7)
  bool pendingSync;

  @HiveField(8)
  Vendor? vendor;

  @HiveField(9)
  List<CustomerContact>? customerContacts;

  @HiveField(10)
  PropertyDetails? propertyDetails;

  @HiveField(11)
  bool keysOut;

  @HiveField(12)
  bool keysIn;

  @HiveField(13)
  bool hoa;

  @HiveField(14)
  String? signature;

  @HiveField(15)
  List<WorkItem>? workItems;

  @HiveField(16)
  String? issueCategory;

  @HiveField(17)
  String? issueDescription;

  @HiveField(18)
  DateTime? startedAt;

  @HiveField(19)
  double? maintenanceLimit;

  @HiveField(20)
  String? jobType;

  Job({
    required this.serviceOrderNumber,
    required this.issueTitle,
    required this.address,
    required this.unitNumber,
    this.isCompleted = false,
    this.timesheet,
    this.completedAt,
    this.pendingSync = false,
    this.vendor,
    this.customerContacts,
    this.propertyDetails,
    this.keysOut = false,
    this.keysIn = false,
    this.hoa = false,
    this.signature,
    this.workItems,
    this.issueCategory,
    this.issueDescription,
    this.startedAt,
    this.maintenanceLimit,
    this.jobType,
  });

  String get fullAddress => '$address, Unit $unitNumber';

  bool get isInProgress => startedAt != null && !isCompleted;

  Duration? get elapsedTime {
    if (startedAt == null) return null;
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      serviceOrderNumber: json['service_order_number'] as String,
      issueTitle: json['issue_title'] as String,
      address: json['address'] as String,
      unitNumber: json['unit_number'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      timesheet: json['timesheet'] != null
          ? ParsedTimesheet.fromJson(json['timesheet'] as Map<String, dynamic>)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      pendingSync: json['pending_sync'] as bool? ?? false,
      vendor: json['vendor'] != null
          ? Vendor.fromJson(json['vendor'] as Map<String, dynamic>)
          : null,
      customerContacts: json['customer_contacts'] != null
          ? (json['customer_contacts'] as List)
              .map((c) => CustomerContact.fromJson(c as Map<String, dynamic>))
              .toList()
          : null,
      propertyDetails: json['property_details'] != null
          ? PropertyDetails.fromJson(json['property_details'] as Map<String, dynamic>)
          : null,
      keysOut: json['keys_out'] as bool? ?? false,
      keysIn: json['keys_in'] as bool? ?? false,
      hoa: json['hoa'] as bool? ?? false,
      signature: json['signature'] as String?,
      workItems: json['work_items'] != null
          ? (json['work_items'] as List)
              .map((w) => WorkItem.fromJson(w as Map<String, dynamic>))
              .toList()
          : null,
      issueCategory: json['issue_category'] as String?,
      issueDescription: json['issue_description'] as String?,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      maintenanceLimit: json['maintenance_limit'] != null
          ? (json['maintenance_limit'] as num).toDouble()
          : null,
      jobType: json['job_type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_order_number': serviceOrderNumber,
      'issue_title': issueTitle,
      'address': address,
      'unit_number': unitNumber,
      'is_completed': isCompleted,
      'timesheet': timesheet?.toJson(),
      'completed_at': completedAt?.toIso8601String(),
      'pending_sync': pendingSync,
      'vendor': vendor?.toJson(),
      'customer_contacts': customerContacts?.map((c) => c.toJson()).toList(),
      'property_details': propertyDetails?.toJson(),
      'keys_out': keysOut,
      'keys_in': keysIn,
      'hoa': hoa,
      'signature': signature,
      'work_items': workItems?.map((w) => w.toJson()).toList(),
      'issue_category': issueCategory,
      'issue_description': issueDescription,
      'started_at': startedAt?.toIso8601String(),
      'maintenance_limit': maintenanceLimit,
      'job_type': jobType,
    };
  }

  Job copyWith({
    String? serviceOrderNumber,
    String? issueTitle,
    String? address,
    String? unitNumber,
    bool? isCompleted,
    ParsedTimesheet? timesheet,
    DateTime? completedAt,
    bool? pendingSync,
    Vendor? vendor,
    List<CustomerContact>? customerContacts,
    PropertyDetails? propertyDetails,
    bool? keysOut,
    bool? keysIn,
    bool? hoa,
    String? signature,
    List<WorkItem>? workItems,
    String? issueCategory,
    String? issueDescription,
    DateTime? startedAt,
    double? maintenanceLimit,
    String? jobType,
  }) {
    return Job(
      serviceOrderNumber: serviceOrderNumber ?? this.serviceOrderNumber,
      issueTitle: issueTitle ?? this.issueTitle,
      address: address ?? this.address,
      unitNumber: unitNumber ?? this.unitNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      timesheet: timesheet ?? this.timesheet,
      completedAt: completedAt ?? this.completedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      vendor: vendor ?? this.vendor,
      customerContacts: customerContacts ?? this.customerContacts,
      propertyDetails: propertyDetails ?? this.propertyDetails,
      keysOut: keysOut ?? this.keysOut,
      keysIn: keysIn ?? this.keysIn,
      hoa: hoa ?? this.hoa,
      signature: signature ?? this.signature,
      workItems: workItems ?? this.workItems,
      issueCategory: issueCategory ?? this.issueCategory,
      issueDescription: issueDescription ?? this.issueDescription,
      startedAt: startedAt ?? this.startedAt,
      maintenanceLimit: maintenanceLimit ?? this.maintenanceLimit,
      jobType: jobType ?? this.jobType,
    );
  }
}
