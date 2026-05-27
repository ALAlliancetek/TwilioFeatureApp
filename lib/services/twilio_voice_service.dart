// lib/services/twilio_voice_service.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_voice/twilio_voice.dart';
import 'package:twilio_feature_app/core/errors/app_exception.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

final twilioVoiceServiceProvider = Provider<TwilioVoiceService>((ref) => TwilioVoiceService());

class TwilioVoiceService {
  final _callEventController = StreamController<CallEvent>.broadcast();

  Stream<CallEvent> get callEvents => _callEventController.stream;

  Future<void> initialize({required String accessToken}) async {
    try {
      AppLogger.info('[TwilioVoice] Initializing...');
      await TwilioVoice.instance.setTokens(accessToken: accessToken);

      TwilioVoice.instance.callEventsListener.listen((event) {
        AppLogger.info('[TwilioVoice] Event: $event');
        _callEventController.add(event);
      });
    } catch (e, st) {
      AppLogger.error('[TwilioVoice] Initialization failed', error: e, stackTrace: st);
      throw TwilioAppException(message: 'Failed to initialize voice service');
    }
  }

  Future<bool?> makeCall({required String to, required String from}) async {
    try {
      AppLogger.info('[TwilioVoice] Making call to: $to');
      return await TwilioVoice.instance.call.place(to: to, from: from);
    } catch (e, st) {
      AppLogger.error('[TwilioVoice] Make call failed', error: e, stackTrace: st);
      throw TwilioAppException(message: 'Failed to make voice call');
    }
  }

  Future<bool?> hangUp() async {
    try {
      AppLogger.info('[TwilioVoice] Hanging up...');
      return await TwilioVoice.instance.call.hangUp();
    } catch (e, st) {
      AppLogger.error('[TwilioVoice] Hang up failed', error: e, stackTrace: st);
      return false;
    }
  }

  Future<bool> toggleMute() async {
    try {
      final muted = await TwilioVoice.instance.call.isMuted() ?? false;
      await TwilioVoice.instance.call.toggleMute(!muted);
      AppLogger.debug('[TwilioVoice] Mute toggled: ${!muted}');
      return !muted;
    } catch (e, st) {
      AppLogger.error('[TwilioVoice] Toggle mute failed', error: e, stackTrace: st);
      return false;
    }
  }

  Future<void> toggleSpeaker({required bool enable}) async {
    try {
      await TwilioVoice.instance.call.toggleSpeaker(enable);
      AppLogger.debug('[TwilioVoice] Speaker ${enable ? "on" : "off"}');
    } catch (e, st) {
      AppLogger.error('[TwilioVoice] Toggle speaker failed', error: e, stackTrace: st);
    }
  }

  Future<bool?> isMuted() => TwilioVoice.instance.call.isMuted();

  void dispose() {
    _callEventController.close();
  }
}
