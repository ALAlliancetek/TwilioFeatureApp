// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_record_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallRecordModel _$CallRecordModelFromJson(Map<String, dynamic> json) =>
    CallRecordModel(
      id: json['id'] as String,
      callerId: json['caller_id'] as String,
      callerName: json['caller_name'] as String,
      calleeId: json['callee_id'] as String,
      calleeName: json['callee_name'] as String,
      callType: $enumDecode(_$CallTypeEnumMap, json['call_type']),
      callDirection:
          $enumDecode(_$CallDirectionEnumMap, json['call_direction']),
      status: $enumDecode(_$CallStatusEnumMap, json['status']),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      startedAt: DateTime.parse(json['started_at'] as String),
      endedAt: json['ended_at'] == null
          ? null
          : DateTime.parse(json['ended_at'] as String),
    );

Map<String, dynamic> _$CallRecordModelToJson(CallRecordModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'caller_id': instance.callerId,
      'caller_name': instance.callerName,
      'callee_id': instance.calleeId,
      'callee_name': instance.calleeName,
      'call_type': _$CallTypeEnumMap[instance.callType]!,
      'call_direction': _$CallDirectionEnumMap[instance.callDirection]!,
      'status': _$CallStatusEnumMap[instance.status]!,
      'duration_seconds': instance.durationSeconds,
      'started_at': instance.startedAt.toIso8601String(),
      'ended_at': instance.endedAt?.toIso8601String(),
    };

const _$CallTypeEnumMap = {
  CallType.video: 'video',
  CallType.voice: 'voice',
};

const _$CallDirectionEnumMap = {
  CallDirection.outgoing: 'outgoing',
  CallDirection.incoming: 'incoming',
};

const _$CallStatusEnumMap = {
  CallStatus.completed: 'completed',
  CallStatus.missed: 'missed',
  CallStatus.declined: 'declined',
  CallStatus.failed: 'failed',
};
