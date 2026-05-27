// lib/features/video_call/presentation/pages/video_call_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:twilio_programmable_video/twilio_programmable_video.dart';
import 'package:twilio_feature_app/features/video_call/presentation/providers/video_call_provider.dart';
import 'package:twilio_feature_app/features/video_call/presentation/widgets/call_control_button.dart';
import 'package:twilio_feature_app/features/video_call/presentation/widgets/call_timer_widget.dart';
import 'package:twilio_feature_app/services/twilio_video_service.dart';

class VideoCallPage extends ConsumerStatefulWidget {
  final String roomName;
  final String token;

  const VideoCallPage({super.key, required this.roomName, required this.token});

  @override
  ConsumerState<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends ConsumerState<VideoCallPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.token.isNotEmpty) {
        ref.read(videoCallProvider.notifier).connect(
              token: widget.token,
              roomName: widget.roomName,
            );
      }
    });
  }

  @override
  void dispose() {
    ref.read(videoCallProvider.notifier).disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final callState = ref.watch(videoCallProvider);
    final videoService = ref.read(twilioVideoServiceProvider);
    final localVideoTrack = videoService.localVideoTrack;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote participant video (full screen)
          if (callState.status == VideoCallStatus.connected &&
              callState.remoteParticipants.isNotEmpty)
            _buildRemoteVideo(callState.remoteParticipants.first)
          else
            _buildConnectingView(callState),

          // Local preview (small overlay)
          if (localVideoTrack != null && !callState.isCameraOff)
            Positioned(
              top: 60,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 100,
                  height: 150,
                  child: localVideoTrack.widget(),
                ),
              ),
            ),

          // Top bar with room name & timer
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.roomName,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (callState.status == VideoCallStatus.connected)
                      CallTimerWidget(startTime: DateTime.now()),
                  ],
                ),
              ),
            ),
          ),

          // Control buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    CallControlButton(
                      icon: callState.isMuted ? Icons.mic_off : Icons.mic,
                      label: callState.isMuted ? 'Unmute' : 'Mute',
                      onPressed: () => ref.read(videoCallProvider.notifier).toggleMute(),
                    ),
                    CallControlButton(
                      icon: Icons.call_end,
                      label: 'End',
                      backgroundColor: Colors.red,
                      size: 64,
                      onPressed: () {
                        ref.read(videoCallProvider.notifier).disconnect();
                        Navigator.of(context).pop();
                      },
                    ),
                    CallControlButton(
                      icon: callState.isCameraOff ? Icons.videocam_off : Icons.videocam,
                      label: callState.isCameraOff ? 'Camera On' : 'Camera Off',
                      onPressed: () => ref.read(videoCallProvider.notifier).toggleCamera(),
                    ),
                    CallControlButton(
                      icon: Icons.flip_camera_ios,
                      label: 'Flip',
                      onPressed: () => ref.read(videoCallProvider.notifier).switchCamera(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemoteVideo(RemoteParticipant participant) {
    final videoTracks = participant.remoteVideoTracks;
    if (videoTracks.isNotEmpty && videoTracks.first.remoteVideoTrack != null) {
      return SizedBox.expand(child: videoTracks.first.remoteVideoTrack!.widget());
    }
    return const Center(child: Icon(Icons.person, size: 80, color: Colors.white54));
  }

  Widget _buildConnectingView(VideoCallState callState) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.videocam, size: 80, color: Colors.white54),
          const Gap(16),
          Text(
            callState.status == VideoCallStatus.connecting
                ? 'Connecting...'
                : callState.status == VideoCallStatus.failed
                    ? callState.errorMessage ?? 'Failed to connect'
                    : 'Waiting for participants...',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          if (callState.status == VideoCallStatus.connecting) ...[
            const Gap(16),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ],
      ),
    );
  }
}
