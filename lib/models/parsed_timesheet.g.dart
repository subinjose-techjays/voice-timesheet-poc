// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parsed_timesheet.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParsedTimesheetAdapter extends TypeAdapter<ParsedTimesheet> {
  @override
  final int typeId = 2;

  @override
  ParsedTimesheet read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParsedTimesheet(
      workDescription: fields[0] as String,
      hours: fields[1] as double?,
      materials: (fields[2] as List?)?.cast<MaterialItem>(),
      receipts: (fields[3] as List?)?.cast<Receipt>(),
    );
  }

  @override
  void write(BinaryWriter writer, ParsedTimesheet obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.workDescription)
      ..writeByte(1)
      ..write(obj.hours)
      ..writeByte(2)
      ..write(obj.materials)
      ..writeByte(3)
      ..write(obj.receipts);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedTimesheetAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
