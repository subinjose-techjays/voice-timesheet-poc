// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkItemAdapter extends TypeAdapter<WorkItem> {
  @override
  final int typeId = 4;

  @override
  WorkItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkItem(
      id: fields[0] as String,
      description: fields[1] as String,
      hours: fields[2] as double?,
      hasMaterial: fields[3] as bool,
      materialDescription: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, WorkItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.hours)
      ..writeByte(3)
      ..write(obj.hasMaterial)
      ..writeByte(4)
      ..write(obj.materialDescription);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
