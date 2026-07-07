import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

part 'video_call_screen.g.dart';

// ── Token fetch provider ───────────────────────────────────────────────────────

class VideoTokenData {
  final String token;
  final String channel;
  final String appId;
  final int uid;
  const VideoTokenData({
    required this.token,
    required this.channel,
    required this.appId,
    required this.uid,
  });
}

@riverpod
Future<VideoTokenData> videoToken(VideoTokenRef ref, int appointmentId) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/video/token/$appointmentId');
  return VideoTokenData(
    token: response.data['token'],
    channel: response.data['channel'],
    appId: response.data['app_id'],
    uid: response.data['uid'],
  );
}

// ── Video call screen ──────────────────────────────────────────────────────────

class VideoCallScreen extends ConsumerStatefulWidget {
  final int appointmentId;
  const VideoCallScreen({super.key, required this.appointmentId});

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  RtcEngine? _engine;
  bool _joined = false;
  bool _remotePeerJoined = false;
  bool _micMuted = false;
  bool _camOff = false;
  int? _remoteUid;

  @override
  void dispose() {
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  Future<void> _initAgora(VideoTokenData data) async {
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(RtcEngineContext(appId: data.appId));

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          if (mounted) setState(() => _joined = true);
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          if (mounted)
            setState(() {
              _remoteUid = remoteUid;
              _remotePeerJoined = true;
            });
        },
        onUserOffline: (connection, remoteUid, reason) {
          if (mounted)
            setState(() {
              _remoteUid = null;
              _remotePeerJoined = false;
            });
        },
      ),
    );

    await _engine!.enableVideo();
    await _engine!.startPreview();
    await _engine!.joinChannel(
      token: data.token,
      channelId: data.channel,
      uid: data.uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  void _toggleMic() {
    setState(() => _micMuted = !_micMuted);
    _engine?.muteLocalAudioStream(_micMuted);
  }

  void _toggleCam() {
    setState(() => _camOff = !_camOff);
    _engine?.muteLocalVideoStream(_camOff);
  }

  void _endCall() {
    _engine?.leaveChannel();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokenAsync = ref.watch(videoTokenProvider(widget.appointmentId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: tokenAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text('Connecting...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                '$e',
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
        data: (data) {
          // Init engine once when token is ready
          if (_engine == null) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _initAgora(data),
            );
          }

          return Stack(
            children: [
              // Remote video (full screen)
              if (_remotePeerJoined && _remoteUid != null)
                AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: _engine!,
                    canvas: VideoCanvas(uid: _remoteUid),
                    connection: RtcConnection(channelId: data.channel),
                  ),
                )
              else
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person, size: 80, color: Colors.white54),
                      const SizedBox(height: 12),
                      Text(
                        _joined
                            ? 'Waiting for the other participant...'
                            : 'Joining channel...',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

              // Local video (picture-in-picture)
              if (_engine != null && !_camOff)
                Positioned(
                  top: 48,
                  right: 16,
                  width: 100,
                  height: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AgoraVideoView(
                      controller: VideoViewController(
                        rtcEngine: _engine!,
                        canvas: const VideoCanvas(uid: 0),
                      ),
                    ),
                  ),
                ),

              // Controls
              Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ControlBtn(
                      icon: _micMuted ? Icons.mic_off : Icons.mic,
                      color: _micMuted ? Colors.red : Colors.white,
                      onTap: _toggleMic,
                    ),
                    const SizedBox(width: 20),
                    _ControlBtn(
                      icon: Icons.call_end,
                      color: Colors.red,
                      large: true,
                      onTap: _endCall,
                    ),
                    const SizedBox(width: 20),
                    _ControlBtn(
                      icon: _camOff ? Icons.videocam_off : Icons.videocam,
                      color: _camOff ? Colors.red : Colors.white,
                      onTap: _toggleCam,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool large;
  final VoidCallback onTap;

  const _ControlBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = large ? 72.0 : 56.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: large ? Colors.red : Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: large ? Colors.white : color,
          size: large ? 32 : 24,
        ),
      ),
    );
  }
}
