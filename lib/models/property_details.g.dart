// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_details.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PropertyDetailsAdapter extends TypeAdapter<PropertyDetails> {
  @override
  final int typeId = 7;

  @override
  PropertyDetails read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyDetails(
      address: fields[0] as String,
      unitNumber: fields[1] as String?,
      propertyType: fields[2] as String?,
      maintenanceLimit: fields[3] as double?,
      accessCode: fields[4] as String?,
      gateCode: fields[5] as String?,
      notes: fields[6] as String?,
      isOccupied: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyDetails obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.address)
      ..writeByte(1)
      ..write(obj.unitNumber)
      ..writeByte(2)
      ..write(obj.propertyType)
      ..writeByte(3)
      ..write(obj.maintenanceLimit)
      ..writeByte(4)
      ..write(obj.accessCode)
      ..writeByte(5)
      ..write(obj.gateCode)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.isOccupied);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyDetailsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
