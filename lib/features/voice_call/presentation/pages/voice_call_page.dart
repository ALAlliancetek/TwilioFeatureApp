// lib/features/voice_call/presentation/pages/voice_call_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:twilio_feature_app/features/video_call/presentation/widgets/call_control_button.dart';
import 'package:twilio_feature_app/features/video_call/presentation/widgets/call_timer_widget.dart';
import 'package:twilio_feature_app/features/voice_call/presentation/providers/voice_call_provider.dart';

class VoiceCallPage extends ConsumerStatefulWidget {
  final String to;

  const VoiceCallPage({super.key, required this.to});

  @override
  ConsumerState<VoiceCallPage> createState() => _VoiceCallPageState();
}

class _VoiceCallPageState extends ConsumerState<VoiceCallPage> {
  DateTime? _connectedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.to.isNotEmpty) {
        ref.read(voiceCallProvider.notifier).makeCall(
              to: widget.to,
              from: 'app',
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final callState = ref.watch(voiceCallProvider);

    if (callState.status == VoiceCallStatus.connected && _connectedAt == null) {
      _connectedAt = DateTime.now();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const Gap(48),
            // Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 52, color: Colors.white),
            ),
            const Gap(24),
            Text(
              widget.to,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(12),
            _buildStatusText(callState),
            const Spacer(),
            // Controls
            if (_connectedAt != null) ...[
              CallTimerWidget(startTime: _connectedAt!),
              const Gap(24),
            ],
            Padding(
              padding: const EdgeInsets.all(40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CallControlButton(
                    icon: callState.isMuted ? Icons.mic_off : Icons.mic,
                    label: callState.isMuted ? 'Unmute' : 'Mute',
                    onPressed: () => ref.read(voiceCallProvider.notifier).toggleMute(),
                  ),
                  CallControlButton(
                    icon: Icons.call_end,
                    label: 'End',
                    backgroundColor: Colors.red,
                    size: 64,
                    onPressed: () {
                      ref.read(voiceCallProvider.notifier).hangUp();
                      Navigator.of(context).pop();
                    },
                  ),
                  CallControlButton(
                    icon: callState.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                    label: callState.isSpeakerOn ? 'Speaker On' : 'Speaker',
                    onPressed: () => ref.read(voiceCallProvider.notifier).toggleSpeaker(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusText(VoiceCallState callState) {
    final text = switch (callState.status) {
      VoiceCallStatus.calling => 'Calling...',
      VoiceCallStatus.ringing => 'Ringing...',
      VoiceCallStatus.connected => 'Connected',
      VoiceCallStatus.ended => 'Call Ended',
      VoiceCallStatus.failed => callState.errorMessage ?? 'Failed',
      _ => '',
    };
    return Text(
      text,
      style: const TextStyle(color: Colors.white60, fontSize: 16),
    );
  }
}

