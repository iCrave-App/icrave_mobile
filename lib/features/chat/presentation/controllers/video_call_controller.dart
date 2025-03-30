import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

class VideoCallController extends GetxController {
  final String channelName;
  final String token;
  late RtcEngine agoraEngine;
  final remoteUids = <int>[].obs;
  final Rx<Duration> elapsedTime = Duration.zero.obs;
  final RxBool isMuted = false.obs;
  final RxBool isCameraOn = true.obs;
  final RxBool isSpeaker = false.obs;
  final RxString callState = "Connecting...".obs;
  final RxBool hasConnected = false.obs;
  Timer? _timer;

  late int _retryCount = 0;
  Timer? _reconnectTimer;
  final int _maxRetries = 3;
  final int _reconnectInterval = 5; // seconds

  VideoCallController({
    required this.channelName,
    required this.token
  });

  @override
  void onInit() {
    super.onInit();
    _initAgora();
  }

  Future<void> _initAgora() async {
    try {
      agoraEngine = createAgoraRtcEngine();
      await agoraEngine.initialize(RtcEngineContext(
        appId: CraveConstants.agoraAppId,
      ));

      await agoraEngine.enableVideo();
      await agoraEngine.enableAudio();
      _setupVideoConfig();
      _registerHandlers();
      await _joinChannel(token);
    } catch (e) {
      callState.value = "Failed to initialize: ${e.toString()}";
      endCall();
    }
  }

  void _setupVideoConfig() {
    agoraEngine.setChannelProfile(ChannelProfileType.channelProfileCommunication);
    agoraEngine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    agoraEngine.setVideoEncoderConfiguration(const VideoEncoderConfiguration(
      dimensions: VideoDimensions(width: 640, height: 480),
       frameRate: 15,
      orientationMode: OrientationMode.orientationModeAdaptive,
    ));
  }

  void _registerHandlers() {
    agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (_, __) {
          hasConnected.value = true;
          callState.value = "Waiting for participant...";
          _startTimer();
        },
        onUserJoined: (_, uid, __) {
          remoteUids.add(uid);
          callState.value = "Connected";
        },
        onUserOffline: (_, uid, __) {
          remoteUids.remove(uid);
          if (remoteUids.isEmpty) endCall();
        },
        onError: (err, msg) {
          callState.value = "Error: $msg";
          endCall();
        },
        onConnectionStateChanged: (connection, state, reason) {
          if (state == ConnectionStateType.connectionStateReconnecting) {
            _handleConnectionLost();
          }
          if (state == ConnectionStateType.connectionStateConnected) {
            _reconnectTimer?.cancel();
            callState.value = "Connected";
          }
        },
        onLeaveChannel: (_, __) => _cleanup(),

      ),
    );
  }

  Future<void> _joinChannel(String token) async {
    try {
      await agoraEngine.joinChannel(
        token: token,
        channelId: channelName,
        uid: 0,
        options: const ChannelMediaOptions(),
      );
    } catch (e) {
      callState.value = "Join failed: ${e.toString()}";
      endCall();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedTime.value += const Duration(seconds: 1);
    });
  }

  void toggleMute() {
    isMuted.toggle();
    agoraEngine.muteLocalAudioStream(isMuted.value);
  }

  void toggleCamera() {
    isCameraOn.toggle();
    agoraEngine.muteLocalVideoStream(!isCameraOn.value);
  }

  void switchCamera() {
    agoraEngine.switchCamera();
  }

  void toggleSpeaker() {
    isSpeaker.toggle();
    agoraEngine.setEnableSpeakerphone(isSpeaker.value);
  }

  void endCall() {
    _timer?.cancel();
    agoraEngine.leaveChannel();
    Get.back();
  }

  void _cleanup() {
    remoteUids.clear();
    hasConnected.value = false;
  }

  @override
  void onClose() {
    _reconnectTimer?.cancel();
    _timer?.cancel();
    agoraEngine.release();
    super.onClose();
  }

  void _handleConnectionLost() {
    callState.value = "Reconnecting...";
    _retryCount = 0;

    if (_reconnectTimer?.isActive ?? false) {
      _reconnectTimer?.cancel();
    }

    _reconnectTimer = Timer.periodic(Duration(seconds: _reconnectInterval), (timer) async {
      if (_retryCount >= _maxRetries) {
        _handleReconnectFailure();
        timer.cancel();
        return;
      }

      _retryCount++;
      debugPrint('Reconnection attempt $_retryCount');

      if (await _checkNetworkConnection()) {
        await _rejoinChannel();
        timer.cancel();
      } else {
        callState.value = "Reconnecting... (Attempt $_retryCount/$_maxRetries)";
      }
    });
  }

  Future<bool> _checkNetworkConnection() async {
    // Implement proper network checking
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<void> _rejoinChannel() async {
    try {
      await agoraEngine.leaveChannel();
      await _joinChannel(token);
      callState.value = "Reconnected!";
    } catch (e) {
      debugPrint('Reconnect failed: $e');
      _handleReconnectFailure();
    }
  }

  void _handleReconnectFailure() {
    callState.value = "Connection failed. Ending call...";
    Future.delayed(const Duration(seconds: 2), endCall);
  }



}