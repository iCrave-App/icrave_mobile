
import 'dart:async';
import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class VideoCallController extends GetxController {
  VideoCallController({required this.userData, required this.isInitiator});

  final PotentialMatch userData;
  final bool isInitiator;

  final ChatService _chatService = Get.find<ChatService>();

  late final RtcEngine _agoraEngine;
  final remoteUids = <int>[].obs;

  final Rx<Duration> elapsedTime = Duration.zero.obs;
  final RxBool isMuted = false.obs;
  final RxBool isCameraOn = true.obs;
  final RxBool isSpeaker = false.obs;
  final RxString callState = 'Connecting…'.obs;
  final RxBool isLocalJoined = false.obs;
  final RxBool isRemoteJoined = false.obs;

  String? _token;
  String? _channelName;

  RtcEngine get engine => _agoraEngine;
  String get channelName => _channelName ?? '';


  Timer? _timer;
  Timer? _reconnectTimer;
  bool _hasEnded = false;
  int _retryCount = 0;

  static const int _maxRetries = 3;
  static const int _reconnectIntervalSeconds = 5;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAgora());
  }

  Future<void> _requestPermissions() async {
    final statuses = await [Permission.camera, Permission.microphone].request();
    if (statuses[Permission.camera] != PermissionStatus.granted ||
        statuses[Permission.microphone] != PermissionStatus.granted) {
      throw Exception('Camera and microphone permissions are required');
    }
  }

  Future<void> _initAgora() async {
    try {
      await _requestPermissions();
      await _fetchRtcToken(userData.id);
      if (_token == null || _channelName == null) {
        throw Exception('Missing Agora credentials');
      }

      _agoraEngine = createAgoraRtcEngine();
      await _agoraEngine.initialize(
        const RtcEngineContext(appId: CraveConstants.agoraAppId),
      );

      await _agoraEngine.setChannelProfile(
        ChannelProfileType.channelProfileCommunication,
      );
      await _agoraEngine.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );
      await _agoraEngine.enableAudio();
      await _agoraEngine.enableVideo();
      await _agoraEngine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 640, height: 480),
          frameRate: 15,
          orientationMode: OrientationMode.orientationModeAdaptive,
        ),
      );

      _registerHandlers();
      await _joinChannel();
      await _agoraEngine.startPreview();
    } catch (e, stackTrace) {
      log('Video call initialisation failed: $e',
          name: 'VideoCallController', stackTrace: stackTrace);
      callState.value = 'Failed to start call';
      endCall();
    }
  }

  Future<void> _fetchRtcToken(String receiverId) async {
    showLoading();
    try {
      final ApiResponse response = await _chatService.fetchRtcToken(receiverId);
      if (!response.isSuccess) {
        throw Exception(response.message ?? 'Unable to fetch video token');
      }

      final data = response.data;
      if (data is Map) {
        final map = Map<String, dynamic>.from(data as Map);
        _token = map['token']?.toString();
        _channelName = map['channelName']?.toString();
      } else if (data is String) {
        _token = data;
        _channelName = receiverId;
      }

      if ((_token ?? '').isEmpty || (_channelName ?? '').isEmpty) {
        throw Exception('Invalid video token payload');
      }
    } catch (e, stackTrace) {
      log('Error fetching video token: $e',
          name: 'VideoCallController', stackTrace: stackTrace);
      showError('Unable to start video call. Please try again.');
      rethrow;
    } finally {
      final navigator = NavigationService().navigatorKey.currentState;
      if (navigator?.canPop() ?? false) {
        navigator!.pop();
      }
    }
  }

  void _registerHandlers() {
    _agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (_, __) {
          isLocalJoined.value = true;
          callState.value = 'Waiting for participant…';
          if (!isInitiator) {
            _startTimer();
          }
        },
        onUserJoined: (_, uid, __) {
          remoteUids.add(uid);
          isRemoteJoined.value = true;
          callState.value = 'Connected';
          if (isInitiator && _timer == null) {
            _startTimer();
          }
        },
        onUserOffline: (_, uid, __) {
          remoteUids.remove(uid);
          if (remoteUids.isEmpty) {
            callState.value = 'Participant left';
            _scheduleCallEnd();
          }
        },
        onLeaveChannel: (_, __) {
          isLocalJoined.value = false;
          isRemoteJoined.value = false;
          remoteUids.clear();
          _stopTimer();
        },
        onError: (error, message) {
          log('Agora error $error: $message', name: 'VideoCallController');
          callState.value = 'Connection error';
          _scheduleCallEnd();
        },
        onConnectionStateChanged: (connection, state, reason) {
          if (state == ConnectionStateType.connectionStateReconnecting) {
            _handleConnectionLost();
          } else if (state == ConnectionStateType.connectionStateConnected) {
            _reconnectTimer?.cancel();
            callState.value = isRemoteJoined.value ? 'Connected' : 'Waiting for participant…';
          }
        },
      ),
    );
  }

  Future<void> _joinChannel() async {
    try {
      await _agoraEngine.joinChannel(
        token: _token??"",
        channelId: _channelName!,
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
        ),
      );
    } catch (e, stackTrace) {
      log('Failed to join video channel: $e',
          name: 'VideoCallController', stackTrace: stackTrace);
      callState.value = 'Unable to join channel';
      endCall();
    }
  }

  void toggleMute() {
    isMuted.toggle();
    _agoraEngine.muteLocalAudioStream(isMuted.value);
  }

  Future<void> toggleCamera() async {
    final enable = !isCameraOn.value;
    isCameraOn.value = enable;

    await _agoraEngine.muteLocalVideoStream(!enable);
    await _agoraEngine.enableLocalVideo(enable);

    if (enable) {
      await _agoraEngine.startPreview();
    } else {
      await _agoraEngine.stopPreview();
    }
  }

  Future<void> switchCamera() async {
    try {
      await _agoraEngine.switchCamera();
      if (isCameraOn.value) {
        await _agoraEngine.startPreview();
      }
    } catch (e) {
      log('Failed to switch camera: $e', name: 'VideoCallController');
    }
  }

  void toggleSpeaker() {
    isSpeaker.toggle();
    _agoraEngine.setEnableSpeakerphone(isSpeaker.value);
  }

  void _startTimer() {
    _stopTimer();
    elapsedTime.value = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedTime.value += const Duration(seconds: 1);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _handleConnectionLost() {
    callState.value = 'Reconnecting…';
    _retryCount = 0;
    _reconnectTimer?.cancel();

    _reconnectTimer = Timer.periodic(
      const Duration(seconds: _reconnectIntervalSeconds),
      (timer) async {
        if (_retryCount >= _maxRetries) {
          _handleReconnectFailure();
          timer.cancel();
          return;
        }

        _retryCount++;
        log('Video reconnect attempt $_retryCount', name: 'VideoCallController');

        if (await _hasNetworkConnection()) {
          await _attemptRejoin();
          timer.cancel();
        } else {
          callState.value = 'Reconnecting… ($_retryCount/$_maxRetries)';
        }
      },
    );
  }

  Future<bool> _hasNetworkConnection() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> _attemptRejoin() async {
    try {
      await _agoraEngine.leaveChannel();
      await _joinChannel();
      callState.value = isRemoteJoined.value ? 'Connected' : 'Waiting for participant…';
    } catch (e) {
      log('Video reconnect failed: $e', name: 'VideoCallController');
      _handleReconnectFailure();
    }
  }

  void _handleReconnectFailure() {
    callState.value = 'Connection lost';
    _scheduleCallEnd();
  }

  void _scheduleCallEnd() {
    Future.delayed(const Duration(seconds: 2), endCall);
  }

  void endCall() {
    if (_hasEnded) return;
    _hasEnded = true;

    _stopTimer();
    _reconnectTimer?.cancel();

    () async {
      try {
        await _agoraEngine.leaveChannel();
      } catch (_) {}
      try {
        await _agoraEngine.stopPreview();
      } catch (_) {}
      try {
        await _agoraEngine.release();
      } catch (_) {}
    }();

    final navigator = NavigationService().navigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator!.pop();
    }

    if (Get.isRegistered<VideoCallController>()) {
      Get.delete<VideoCallController>();
    }
  }

  @override
  void onClose() {
    _stopTimer();
    _reconnectTimer?.cancel();
    if (!_hasEnded) {
      try {
        _agoraEngine.leaveChannel();
      } catch (_) {}
      try {
         _agoraEngine.stopPreview();
      } catch (_) {}
      try {
        _agoraEngine.release();
      } catch (_) {}
    }
    super.onClose();
  }
}
