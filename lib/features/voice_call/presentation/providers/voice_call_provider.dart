// lib/features/voice_call/presentation/providers/voice_call_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_voice/twilio_voice.dart';
import 'package:twilio_feature_app/services/twilio_voice_service.dart';

enum VoiceCallStatus { idle, calling, ringing, connected, muted, ended, failed }

class VoiceCallState {
  final VoiceCallStatus status;
  final String? toNumber;
  final bool isMuted;
  final bool isSpeakerOn;
  final Duration callDuration;
  final String? errorMessage;

  const VoiceCallState({
    this.status = VoiceCallStatus.idle,
    this.toNumber,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.callDuration = Duration.zero,
    this.errorMessage,
  });

  VoiceCallState copyWith({
    VoiceCallStatus? status,
    String? toNumber,
    bool? isMuted,
    bool? isSpeakerOn,
    Duration? callDuration,
    String? errorMessage,
  }) =>
      VoiceCallState(
        status: status ?? this.status,
        toNumber: toNumber ?? this.toNumber,
        isMuted: isMuted ?? this.isMuted,
        isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
        callDuration: callDuration ?? this.callDuration,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

final voiceCallProvider =
    StateNotifierProvider<VoiceCallNotifier, VoiceCallState>(
        (ref) => VoiceCallNotifier(ref.read(twilioVoiceServiceProvider)));

class VoiceCallNotifier extends StateNotifier<VoiceCallState> {
  final TwilioVoiceService _voiceService;

  VoiceCallNotifier(this._voiceService) : super(const VoiceCallState()) {
    _listenToCallEvents();
  }

  void _listenToCallEvents() {
    _voiceService.callEvents.listen((event) {
      switch (event) {
        case CallEvent.connected:
          state = state.copyWith(status: VoiceCallStatus.connected);
          break;
        case CallEvent.callEnded:
          state = state.copyWith(status: VoiceCallStatus.ended);
          break;
        case CallEvent.ringing:
          state = state.copyWith(status: VoiceCallStatus.ringing);
          break;
        case CallEvent.incoming:
          state = state.copyWith(status: VoiceCallStatus.ringing);
          break;
        default:
          break;
      }
    });
  }

  Future<void> makeCall({required String to, required String from}) async {
    state = state.copyWith(status: VoiceCallStatus.calling, toNumber: to);
    try {
      await _voiceService.makeCall(to: to, from: from);
    } catch (e) {
      state = state.copyWith(
        status: VoiceCallStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> hangUp() async {
    await _voiceService.hangUp();
    state = state.copyWith(status: VoiceCallStatus.ended);
  }

  Future<void> toggleMute() async {
    final isMuted = await _voiceService.toggleMute();
    state = state.copyWith(isMuted: isMuted);
  }

  Future<void> toggleSpeaker() async {
    final newState = !state.isSpeakerOn;
    await _voiceService.toggleSpeaker(enable: newState);
    state = state.copyWith(isSpeakerOn: newState);
  }
}

