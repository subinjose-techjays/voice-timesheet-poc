// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_contact.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerContactAdapter extends TypeAdapter<CustomerContact> {
  @override
  final int typeId = 6;

  @override
  CustomerContact read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomerContact(
      name: fields[0] as String,
      phone: fields[1] as String?,
      email: fields[2] as String?,
      role: fields[3] as String?,
      isPrimary: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerContact obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.phone)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.role)
      ..writeByte(4)
      ..write(obj.isPrimary);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerContactAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
