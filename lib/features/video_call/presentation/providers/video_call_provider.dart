// lib/features/video_call/presentation/providers/video_call_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_programmable_video/twilio_programmable_video.dart';
import 'package:twilio_feature_app/services/twilio_video_service.dart';

enum VideoCallStatus { idle, connecting, connected, reconnecting, disconnected, failed }

class VideoCallState {
  final VideoCallStatus status;
  final Room? room;
  final bool isMuted;
  final bool isCameraOff;
  final bool isFrontCamera;
  final bool isSpeakerOn;
  final Duration callDuration;
  final String? errorMessage;
  final List<RemoteParticipant> remoteParticipants;

  const VideoCallState({
    this.status = VideoCallStatus.idle,
    this.room,
    this.isMuted = false,
    this.isCameraOff = false,
    this.isFrontCamera = true,
    this.isSpeakerOn = true,
    this.callDuration = Duration.zero,
    this.errorMessage,
    this.remoteParticipants = const [],
  });

  VideoCallState copyWith({
    VideoCallStatus? status,
    Room? room,
    bool? isMuted,
    bool? isCameraOff,
    bool? isFrontCamera,
    bool? isSpeakerOn,
    Duration? callDuration,
    String? errorMessage,
    List<RemoteParticipant>? remoteParticipants,
  }) =>
      VideoCallState(
        status: status ?? this.status,
        room: room ?? this.room,
        isMuted: isMuted ?? this.isMuted,
        isCameraOff: isCameraOff ?? this.isCameraOff,
        isFrontCamera: isFrontCamera ?? this.isFrontCamera,
        isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
        callDuration: callDuration ?? this.callDuration,
        errorMessage: errorMessage ?? this.errorMessage,
        remoteParticipants: remoteParticipants ?? this.remoteParticipants,
      );
}

final videoCallProvider =
    StateNotifierProvider<VideoCallNotifier, VideoCallState>(
        (ref) => VideoCallNotifier(ref.read(twilioVideoServiceProvider)));

class VideoCallNotifier extends StateNotifier<VideoCallState> {
  final TwilioVideoService _videoService;

  VideoCallNotifier(this._videoService) : super(const VideoCallState());

  Future<void> connect({required String token, required String roomName}) async {
    state = state.copyWith(status: VideoCallStatus.connecting);
    try {
      final room = await _videoService.connectToRoom(
        accessToken: token,
        roomName: roomName,
      );
      state = state.copyWith(status: VideoCallStatus.connected, room: room);

      _videoService.participantConnected.listen((participant) {
        state = state.copyWith(
          remoteParticipants: [...state.remoteParticipants, participant],
        );
      });

      _videoService.participantDisconnected.listen((participant) {
        state = state.copyWith(
          remoteParticipants: state.remoteParticipants
              .where((p) => p.sid != participant.sid)
              .toList(),
        );
      });
    } catch (e) {
      state = state.copyWith(
        status: VideoCallStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    await _videoService.disconnect();
    state = const VideoCallState(status: VideoCallStatus.disconnected);
  }

  void toggleMute() {
    _videoService.toggleMute();
    state = state.copyWith(isMuted: !state.isMuted);
  }

  void toggleCamera() {
    _videoService.toggleCamera();
    state = state.copyWith(isCameraOff: !state.isCameraOff);
  }

  Future<void> switchCamera() async {
    await _videoService.switchCamera();
    state = state.copyWith(isFrontCamera: !state.isFrontCamera);
  }

  void updateDuration(Duration duration) {
    state = state.copyWith(callDuration: duration);
  }
}

