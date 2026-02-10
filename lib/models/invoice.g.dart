// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvoiceAdapter extends TypeAdapter<Invoice> {
  @override
  final int typeId = 9;

  @override
  Invoice read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Invoice(
      invoiceNumber: fields[0] as String,
      serviceOrderNumber: fields[1] as String,
      billToName: fields[2] as String,
      billToAddress: fields[3] as String?,
      jobAddress: fields[4] as String,
      invoiceDate: fields[5] as DateTime,
      dueDate: fields[6] as DateTime?,
      totalAmount: fields[7] as double,
      paidAmount: fields[8] as double,
      isPaid: fields[9] as bool,
      contactPhone: fields[10] as String?,
      contactEmail: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Invoice obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.invoiceNumber)
      ..writeByte(1)
      ..write(obj.serviceOrderNumber)
      ..writeByte(2)
      ..write(obj.billToName)
      ..writeByte(3)
      ..write(obj.billToAddress)
      ..writeByte(4)
      ..write(obj.jobAddress)
      ..writeByte(5)
      ..write(obj.invoiceDate)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.totalAmount)
      ..writeByte(8)
      ..write(obj.paidAmount)
      ..writeByte(9)
      ..write(obj.isPaid)
      ..writeByte(10)
      ..write(obj.contactPhone)
      ..writeByte(11)
      ..write(obj.contactEmail);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
