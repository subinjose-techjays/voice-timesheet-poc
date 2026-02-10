// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JobAdapter extends TypeAdapter<Job> {
  @override
  final int typeId = 3;

  @override
  Job read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Job(
      serviceOrderNumber: fields[0] as String,
      issueTitle: fields[1] as String,
      address: fields[2] as String,
      unitNumber: fields[3] as String,
      isCompleted: fields[4] as bool,
      timesheet: fields[5] as ParsedTimesheet?,
      completedAt: fields[6] as DateTime?,
      pendingSync: fields[7] as bool,
      vendor: fields[8] as Vendor?,
      customerContacts: (fields[9] as List?)?.cast<CustomerContact>(),
      propertyDetails: fields[10] as PropertyDetails?,
      keysOut: fields[11] as bool,
      keysIn: fields[12] as bool,
      hoa: fields[13] as bool,
      signature: fields[14] as String?,
      workItems: (fields[15] as List?)?.cast<WorkItem>(),
      issueCategory: fields[16] as String?,
      issueDescription: fields[17] as String?,
      startedAt: fields[18] as DateTime?,
      maintenanceLimit: fields[19] as double?,
      jobType: fields[20] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Job obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.serviceOrderNumber)
      ..writeByte(1)
      ..write(obj.issueTitle)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.unitNumber)
      ..writeByte(4)
      ..write(obj.isCompleted)
      ..writeByte(5)
      ..write(obj.timesheet)
      ..writeByte(6)
      ..write(obj.completedAt)
      ..writeByte(7)
      ..write(obj.pendingSync)
      ..writeByte(8)
      ..write(obj.vendor)
      ..writeByte(9)
      ..write(obj.customerContacts)
      ..writeByte(10)
      ..write(obj.propertyDetails)
      ..writeByte(11)
      ..write(obj.keysOut)
      ..writeByte(12)
      ..write(obj.keysIn)
      ..writeByte(13)
      ..write(obj.hoa)
      ..writeByte(14)
      ..write(obj.signature)
      ..writeByte(15)
      ..write(obj.workItems)
      ..writeByte(16)
      ..write(obj.issueCategory)
      ..writeByte(17)
      ..write(obj.issueDescription)
      ..writeByte(18)
      ..write(obj.startedAt)
      ..writeByte(19)
      ..write(obj.maintenanceLimit)
      ..writeByte(20)
      ..write(obj.jobType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
