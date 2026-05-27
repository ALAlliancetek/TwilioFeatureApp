// lib/services/twilio_video_service.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_programmable_video/twilio_programmable_video.dart';
import 'package:twilio_feature_app/core/errors/app_exception.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

final twilioVideoServiceProvider = Provider<TwilioVideoService>((ref) => TwilioVideoService());

class TwilioVideoService {
  Room? _room;
  LocalVideoTrack? _localVideoTrack;
  LocalAudioTrack? _localAudioTrack;
  CameraCapturer? _cameraCapturer;
  bool _isFrontCamera = true;

  final _roomStateController = StreamController<Room?>.broadcast();
  final _participantConnectedController = StreamController<RemoteParticipant>.broadcast();
  final _participantDisconnectedController = StreamController<RemoteParticipant>.broadcast();

  Stream<Room?> get roomStream => _roomStateController.stream;
  Stream<RemoteParticipant> get participantConnected => _participantConnectedController.stream;
  Stream<RemoteParticipant> get participantDisconnected => _participantDisconnectedController.stream;

  Room? get currentRoom => _room;
  LocalVideoTrack? get localVideoTrack => _localVideoTrack;
  LocalAudioTrack? get localAudioTrack => _localAudioTrack;

  bool get isMuted => !(_localAudioTrack?.isEnabled ?? false);
  bool get isCameraOff => !(_localVideoTrack?.isEnabled ?? false);

  Future<Room> connectToRoom({
    required String accessToken,
    required String roomName,
  }) async {
    try {
      AppLogger.info('[TwilioVideo] Connecting to room: $roomName');

      // Get available camera sources
      final sources = await CameraSource.getSources();
      final frontCamera = sources.firstWhere(
        (s) => s.isFrontFacing,
        orElse: () => sources.first,
      );

      _cameraCapturer = CameraCapturer(frontCamera);
      _localAudioTrack = LocalAudioTrack(true, 'microphone');
      _localVideoTrack = LocalVideoTrack(true, _cameraCapturer!);

      final connectOptions = ConnectOptions(
        accessToken,
        roomName: roomName,
        preferredAudioCodecs: [OpusCodec()],
        preferredVideoCodecs: [H264Codec()],
        audioTracks: [_localAudioTrack!],
        videoTracks: [_localVideoTrack!],
        enableDominantSpeaker: true,
        enableNetworkQuality: true,
        networkQualityConfiguration: NetworkQualityConfiguration(
          remote: NetworkQualityVerbosity.NETWORK_QUALITY_VERBOSITY_MINIMAL,
        ),
      );

      _room = await TwilioProgrammableVideo.connect(connectOptions);

      _room!.onConnected.listen((room) {
        AppLogger.info('[TwilioVideo] Connected to room: ${room.name}');
        _roomStateController.add(room);
      });

      _room!.onDisconnected.listen((event) {
        AppLogger.info('[TwilioVideo] Disconnected from room: ${event.room.name}');
        _roomStateController.add(null);
      });

      _room!.onParticipantConnected.listen((event) {
        AppLogger.info('[TwilioVideo] Participant connected: ${event.remoteParticipant.identity}');
        _participantConnectedController.add(event.remoteParticipant);
      });

      _room!.onParticipantDisconnected.listen((event) {
        AppLogger.info('[TwilioVideo] Participant disconnected: ${event.remoteParticipant.identity}');
        _participantDisconnectedController.add(event.remoteParticipant);
      });

      _room!.onReconnecting.listen((_) {
        AppLogger.warning('[TwilioVideo] Reconnecting...');
      });

      _room!.onReconnected.listen((room) {
        AppLogger.info('[TwilioVideo] Reconnected to room: ${room.name}');
      });

      return _room!;
    } catch (e, st) {
      AppLogger.error('[TwilioVideo] Connection failed', error: e, stackTrace: st);
      throw TwilioAppException(message: 'Failed to connect to video room: ${e.toString()}');
    }
  }

  Future<void> disconnect() async {
    try {
      AppLogger.info('[TwilioVideo] Disconnecting...');
      await _room?.disconnect();
      _room = null;
      _localVideoTrack = null;
      _localAudioTrack = null;
      _cameraCapturer = null;
    } catch (e, st) {
      AppLogger.error('[TwilioVideo] Disconnect failed', error: e, stackTrace: st);
    }
  }

  void toggleMute() {
    if (_localAudioTrack != null) {
      final newState = !_localAudioTrack!.isEnabled;
      _localAudioTrack!.enable(newState);
      AppLogger.debug('[TwilioVideo] Audio ${newState ? "unmuted" : "muted"}');
    }
  }

  void toggleCamera() {
    if (_localVideoTrack != null) {
      final newState = !_localVideoTrack!.isEnabled;
      _localVideoTrack!.enable(newState);
      AppLogger.debug('[TwilioVideo] Camera ${newState ? "on" : "off"}');
    }
  }

  Future<void> switchCamera() async {
    try {
      if (_cameraCapturer != null) {
        final sources = await CameraSource.getSources();
        _isFrontCamera = !_isFrontCamera;
        final newSource = _isFrontCamera
            ? sources.firstWhere((s) => s.isFrontFacing, orElse: () => sources.first)
            : sources.firstWhere((s) => s.isBackFacing, orElse: () => sources.last);
        await _cameraCapturer!.switchCamera(newSource);
        AppLogger.debug('[TwilioVideo] Camera switched. Front: $_isFrontCamera');
      }
    } catch (e, st) {
      AppLogger.error('[TwilioVideo] Switch camera failed', error: e, stackTrace: st);
    }
  }

  void dispose() {
    _roomStateController.close();
    _participantConnectedController.close();
    _participantDisconnectedController.close();
  }
}
