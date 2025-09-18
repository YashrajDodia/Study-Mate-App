// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProgressAdapter extends TypeAdapter<UserProgress> {
  @override
  final int typeId = 1;

  @override
  UserProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProgress(
      id: fields[0] as String,
      totalTasksCompleted: fields[1] as int,
      totalStudyMinutes: fields[2] as int,
      currentStreak: fields[3] as int,
      longestStreak: fields[4] as int,
      lastStudyDate: fields[5] as DateTime,
      earnedBadges: (fields[6] as List?)?.cast<String>(),
      dailyStats: (fields[7] as Map?)?.cast<String, int>(),
      weeklyStats: (fields[8] as Map?)?.cast<String, int>(),
      level: fields[9] as int,
      experiencePoints: fields[10] as int,
      createdAt: fields[11] as DateTime,
      updatedAt: fields[12] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, UserProgress obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.totalTasksCompleted)
      ..writeByte(2)
      ..write(obj.totalStudyMinutes)
      ..writeByte(3)
      ..write(obj.currentStreak)
      ..writeByte(4)
      ..write(obj.longestStreak)
      ..writeByte(5)
      ..write(obj.lastStudyDate)
      ..writeByte(6)
      ..write(obj.earnedBadges)
      ..writeByte(7)
      ..write(obj.dailyStats)
      ..writeByte(8)
      ..write(obj.weeklyStats)
      ..writeByte(9)
      ..write(obj.level)
      ..writeByte(10)
      ..write(obj.experiencePoints)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
