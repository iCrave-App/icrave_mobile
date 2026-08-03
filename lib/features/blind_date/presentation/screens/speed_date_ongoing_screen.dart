import 'dart:async';
import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';

class SpeedDateOngoingScreen extends StatefulWidget {
  final String channelId;
  final Map<String, dynamic> partner;
  const SpeedDateOngoingScreen({
    super.key,
    required this.channelId,
    required this.partner,
  });

  @override
  State<SpeedDateOngoingScreen> createState() => _SpeedDateOngoingScreenState();
}

class _SpeedDateOngoingScreenState extends State<SpeedDateOngoingScreen> {
  late final RtcEngine _rtcEngine;
  bool _isLocalJoined = false;
  int? _remoteUid;
  bool _isMuted = false;
  bool _isCameraOn = true;

  // Blurring and Reveal State
  bool _isMeRevealed = false;
  bool _isPartnerRevealed = false;
  bool _bothRevealed = false;

  // Timers
  Timer? _countdownTimer;
  Timer? _statusPollTimer;
  int _secondsRemaining = 180; // 3 minutes

  final Api _api = Get.find<Api>();

  @override
  void initState() {
    super.initState();
    _initAgoraAndJoin();
    _startCountdown();
    _startStatusPolling();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _statusPollTimer?.cancel();
    _leaveAndRelease();
    super.dispose();
  }

  Future<void> _leaveAndRelease() async {
    try {
      await _rtcEngine.leaveChannel();
      await _rtcEngine.release();
    } catch (e) {
      print("Error cleaning up Agora: $e");
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _countdownTimer?.cancel();
            _endCall(timeOut: true);
          }
        });
      }
    });
  }

  void _startStatusPolling() {
    _statusPollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final path = '/blind-date/speed/session/${widget.channelId}';
        final response = await _api.dio.get(path);
        if (response.statusCode == 200) {
          final data = response.data['data'];
          if (mounted) {
            setState(() {
              _isMeRevealed = data['userARevealed'] == true || data['userBRevealed'] == true; // Simple mapping
              _bothRevealed = data['bothRevealed'] == true;
            });
            if (_bothRevealed) {
              _statusPollTimer?.cancel();
            }
          }
        }
      } catch (e) {
        print("Status poll error: $e");
      }
    });
  }

  Future<void> _initAgoraAndJoin() async {
    try {
      // 1. Request permissions
      await [Permission.camera, Permission.microphone].request();

      // 2. Fetch token from backend using our modified users token rtc route
      final tokenPath = '/users/token/rtc?channelName=${widget.channelId}';
      final response = await _api.dio.get(tokenPath);
      if (response.statusCode != 200) {
        throw Exception("Failed to fetch RTC token");
      }
      final rtcToken = response.data['data']['token'];

      // 3. Setup Agora engine
      _rtcEngine = createAgoraRtcEngine();
      await _rtcEngine.initialize(
        const RtcEngineContext(appId: CraveConstants.agoraAppId),
      );

      await _rtcEngine.setChannelProfile(
        ChannelProfileType.channelProfileCommunication,
      );
      await _rtcEngine.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );
      await _rtcEngine.enableAudio();
      await _rtcEngine.enableVideo();
      await _rtcEngine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 640, height: 480),
          frameRate: 15,
          orientationMode: OrientationMode.orientationModeAdaptive,
        ),
      );

      _rtcEngine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            if (mounted) {
              setState(() {
                _isLocalJoined = true;
              });
            }
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
              });
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            if (mounted) {
              setState(() {
                _remoteUid = null;
              });
            }
            _endCall();
          },
        ),
      );

      await _rtcEngine.joinChannel(
        token: rtcToken,
        channelId: widget.channelId,
        uid: 0,
        options: const ChannelMediaOptions(
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
        ),
      );

      await _rtcEngine.startPreview();
    } catch (e) {
      print("Agora init error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error joining video chat lobby")),
        );
        Navigator.pop(context);
      }
    }
  }

  void _toggleMute() async {
    setState(() {
      _isMuted = !_isMuted;
    });
    await _rtcEngine.muteLocalAudioStream(_isMuted);
  }

  void _toggleCamera() async {
    setState(() {
      _isCameraOn = !_isCameraOn;
    });
    await _rtcEngine.muteLocalVideoStream(!_isCameraOn);
    await _rtcEngine.enableLocalVideo(_isCameraOn);
  }

  void _revealProfile() async {
    try {
      final path = '/blind-date/speed/reveal';
      await _api.dio.post(path, data: {'channelId': widget.channelId});
      if (mounted) {
        setState(() {
          _isMeRevealed = true;
        });
      }
    } catch (e) {
      print("Error revealing profile: $e");
    }
  }

  void _endCall({bool timeOut = false}) {
    _leaveAndRelease();
    if (mounted) {
      if (timeOut) {
        _showMatchDecisionDialog();
      } else {
        Navigator.pop(context);
      }
    }
  }

  void _showMatchDecisionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: Text(
            "Time's Up!",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.sp),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40.r,
                backgroundImage: NetworkImage(widget.partner['avatar']),
              ),
              SizedBox(height: 16.h),
              Text(
                "Did you feel a spark with ${widget.partner['firstName']}?",
                style: TextStyle(color: Colors.white70, fontSize: 15.sp),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // exit speed date
              },
              child: Text("No", style: TextStyle(color: Colors.red, fontSize: 16.sp)),
            ),
            ElevatedButton(
              onPressed: () async {
                // Instantly match/like partner in backend match repo
                try {
                  await _api.dio.post('/match', data: {'interactedUserId': widget.partner['_id'], 'action': 'like'});
                } catch (_) {}
                if (mounted) {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // exit speed date
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Liked ${widget.partner['firstName']}! If they liked you back, it's a match!")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text("Yes, Spark!", style: TextStyle(color: Colors.white, fontSize: 16.sp)),
            ),
          ],
        );
      },
    );
  }

  String _formatTimer(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "$mins:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_isLocalJoined
          ? Center(child: HeartBeatAnimation())
          : Stack(
              children: [
                // Remote video view with blur overlay
                Positioned.fill(
                  child: _remoteUid == null
                      ? Container(
                          color: Colors.black,
                          child: Center(
                            child: Text(
                              "Waiting for partner to connect...",
                              style: TextStyle(color: Colors.grey[400], fontSize: 16.sp),
                            ),
                          ),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            AgoraVideoView(
                              controller: VideoViewController.remote(
                                rtcEngine: _rtcEngine,
                                canvas: VideoCanvas(uid: _remoteUid),
                                connection: RtcConnection(channelId: widget.channelId),
                                useFlutterTexture: true,
                              ),
                            ),
                            // Apply heavy blur unless both revealed
                            if (!_bothRevealed)
                              Positioned.fill(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.4),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.blur_on, color: Colors.white54, size: 64.sp),
                                          SizedBox(height: 12.h),
                                          Text(
                                            "Blind Date Blur Active",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 6.h),
                                          Text(
                                            "Tap Reveal Profile below to clear the blur",
                                            style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),

                // Local Camera Preview Thumb
                if (_isCameraOn)
                  Positioned(
                    top: 48.h,
                    right: 16.w,
                    child: Container(
                      width: 110.w,
                      height: 150.h,
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.white30, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14.r),
                        child: AgoraVideoView(
                          controller: VideoViewController(
                            rtcEngine: _rtcEngine,
                            canvas: const VideoCanvas(uid: 0),
                            useFlutterTexture: true,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Top Controls & Countdown Timer
                Positioned(
                  top: 48.h,
                  left: 16.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.red, size: 18),
                        SizedBox(width: 6.w),
                        Text(
                          _formatTimer(_secondsRemaining),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Overlay Buttons & Reveal triggers
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_bothRevealed) ...[
                          ElevatedButton.icon(
                            onPressed: _isMeRevealed ? null : _revealProfile,
                            icon: const Icon(Icons.remove_red_eye),
                            label: Text(_isMeRevealed ? "Waiting for Partner..." : "Reveal Profile"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber[700],
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[800],
                              disabledForegroundColor: Colors.white54,
                              minimumSize: Size(220.w, 48.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                            ),
                          ),
                          SizedBox(height: 16.h),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.black54,
                              radius: 26.r,
                              child: IconButton(
                                icon: Icon(_isMuted ? Icons.mic_off : Icons.mic, color: Colors.white),
                                onPressed: _toggleMute,
                              ),
                            ),
                            CircleAvatar(
                              backgroundColor: Colors.red,
                              radius: 30.r,
                              child: IconButton(
                                icon: const Icon(Icons.call_end, color: Colors.white),
                                onPressed: () => _endCall(),
                              ),
                            ),
                            CircleAvatar(
                              backgroundColor: Colors.black54,
                              radius: 26.r,
                              child: IconButton(
                                icon: Icon(_isCameraOn ? Icons.videocam : Icons.videocam_off, color: Colors.white),
                                onPressed: _toggleCamera,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
