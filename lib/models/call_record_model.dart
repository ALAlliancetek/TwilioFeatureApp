// lib/models/call_record_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'call_record_model.g.dart';

enum CallType { video, voice }
enum CallDirection { outgoing, incoming }
enum CallStatus { completed, missed, declined, failed }

@JsonSerializable()
class CallRecordModel {
  final String id;
  @JsonKey(name: 'caller_id')
  final String callerId;
  @JsonKey(name: 'caller_name')
  final String callerName;
  @JsonKey(name: 'callee_id')
  final String calleeId;
  @JsonKey(name: 'callee_name')
  final String calleeName;
  @JsonKey(name: 'call_type')
  final CallType callType;
  @JsonKey(name: 'call_direction')
  final CallDirection callDirection;
  final CallStatus status;
  @JsonKey(name: 'duration_seconds')
  final int? durationSeconds;
  @JsonKey(name: 'started_at')
  final DateTime startedAt;
  @JsonKey(name: 'ended_at')
  final DateTime? endedAt;

  const CallRecordModel({
    required this.id,
    required this.callerId,
    required this.callerName,
    required this.calleeId,
    required this.calleeName,
    required this.callType,
    required this.callDirection,
    required this.status,
    this.durationSeconds,
    required this.startedAt,
    this.endedAt,
  });

  factory CallRecordModel.fromJson(Map<String, dynamic> json) => _$CallRecordModelFromJson(json);
  Map<String, dynamic> toJson() => _$CallRecordModelToJson(this);

  String get formattedDuration {
    if (durationSeconds == null) return '--:--';
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

