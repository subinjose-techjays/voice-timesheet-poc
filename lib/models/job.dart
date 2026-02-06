import 'parsed_timesheet.dart';

class Job {
  final String serviceOrderNumber;
  final String issueTitle;
  final String address;
  final String unitNumber;
  bool isCompleted;
  ParsedTimesheet? timesheet;
  DateTime? completedAt;

  Job({
    required this.serviceOrderNumber,
    required this.issueTitle,
    required this.address,
    required this.unitNumber,
    this.isCompleted = false,
    this.timesheet,
    this.completedAt,
  });

  String get fullAddress => '$address, Unit $unitNumber';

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
  }) {
    return Job(
      serviceOrderNumber: serviceOrderNumber ?? this.serviceOrderNumber,
      issueTitle: issueTitle ?? this.issueTitle,
      address: address ?? this.address,
      unitNumber: unitNumber ?? this.unitNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      timesheet: timesheet ?? this.timesheet,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
