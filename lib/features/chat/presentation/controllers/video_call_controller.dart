
import 'dart:async';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_invitation_controller.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';

class VideoCallController extends GetxController {
  VideoCallController({
    required this.userData,
    required this.isInitiator,
    String? initialCallId,
    String? overrideChannelName,
    String? overrideToken,
  }) {
    _callId = initialCallId;
    _channelName = overrideChannelName;
    _token = overrideToken;
  }

  PotentialMatch? userData;
  final bool isInitiator;

  final ChatService _chatService = Get.find<ChatService>();
  final VideoCallInvitationController? _invitationController =
      Get.isRegistered<VideoCallInvitationController>()
          ? Get.find<VideoCallInvitationController>()
          : null;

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
  String? _callId;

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

      final targetUserId = userData?.profile.id.isNotEmpty == true
          ? userData!.profile.id
          : (userData?.matchUserId.isNotEmpty == true
              ? userData!.matchUserId
              : (userData?.id ?? ''));

      if (userData != null && userData!.profile.agoraUsername.isEmpty && targetUserId.isNotEmpty) {
        try {
          if (Get.isRegistered<MatchesService>()) {
            final matchesService = Get.find<MatchesService>();
            final profileRes = await matchesService.getUserProfile(targetUserId);
            if (profileRes.isSuccess && profileRes.data != null) {
              final resolvedAgora = profileRes.data['agoraUsername']?.toString() ?? '';
              if (resolvedAgora.isNotEmpty) {
                userData = userData!.copyWith(
                  profile: userData!.profile.copyWith(agoraUsername: resolvedAgora),
                );
              }
            }
          }
        } catch (e) {
          log('Error resolving agoraUsername in VideoCallController: $e');
        }
      }

      if (_token == null || _channelName == null) {
        await _fetchRtcToken(targetUserId);
      }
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
      if (isInitiator) {
        _callId =
            '${DateTime.now().millisecondsSinceEpoch}_${AgoraChatService.client.currentUserId ?? ''}';
        await _sendCallInvite();
      }
      await _joinChannel();
      await _agoraEngine.startPreview();
    } catch (e, stackTrace) {
      log('Video call initialisation failed: $e',
          name: 'VideoCallController', stackTrace: stackTrace);
      callState.value = 'Failed to start call';
      endCall();
    }
  }

  Future<void> _fetchRtcToken(String? receiverId) async {
    if (receiverId == null) {
      throw Exception('Invalid receiver ID');
    }
    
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
      hideLoading();
    }
  }

  Future<void> _sendCallInvite() async {
    if (!isInitiator) {
      return;
    }

    final agoraId = userData?.profile.agoraUsername;
    if (agoraId == null || agoraId.isEmpty) {
      return;
    }

    if ((_channelName ?? '').isEmpty) {
      return;
    }

    final caller = Get.isRegistered<UserData>() ? Get.find<UserData>() : null;

    final attributes = {
      'callId': _callId,
      'channelName': _channelName,
      'token': _token,
      'matchId': userData?.id ?? '',
      'calleeAgoraUsername': agoraId,
      'timestamp': DateTime.now().toIso8601String(),
      'callType': 'video',
      'caller': {
        'agoraUsername': caller?.agoraUsername ??
            AgoraChatService.client.currentUserId ??
            '',
        'firstName': caller?.firstName ?? '',
        'avatar': caller?.pictures.isNotEmpty == true
            ? caller!.pictures.first.url
            : null,
        'age': null,
        'userId': caller?.id ?? '',
      },
    };

    final message = ChatMessage.createCmdSendMessage(
      targetId: agoraId,
      action: 'video_call_invite',
      deliverOnlineOnly: false,
    );
    message.attributes = attributes;

    try {
      await AgoraChatService.client.chatManager.sendMessage(message);
    } catch (e) {
      log('Failed to send video call invite: $e',
          name: 'VideoCallController');
    }
  }

  void _registerHandlers() {
    _agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (_, __) {
          isLocalJoined.value = true;
          callState.value = 'Waiting for participant…';
          if (isInitiator && !isRemoteJoined.value) {
            SoundService.instance.playCallRingtone();
          }
          if (!isInitiator) {
            _startTimer();
          }
        },
        onUserJoined: (_, uid, __) {
          SoundService.instance.stopCallRingtone();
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

  void handleRemoteDecline(String callId) {
    if (_callId == callId && isInitiator && !isRemoteJoined.value) {
      callState.value = 'Call declined';
      _scheduleCallEnd();
    }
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
    SoundService.instance.stopCallRingtone();
    if (_hasEnded) return;
    _hasEnded = true;

    final duration = elapsedTime.value;
    final wasConnected = isRemoteJoined.value;
    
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

    if (isInitiator && !isRemoteJoined.value && _callId != null && userData?.profile.agoraUsername != null) {
      _invitationController?.cancelInvite(
        userData!.profile.agoraUsername,
        _callId!,
      );
    }

    _sendCallMessage(duration, wasConnected);

    if (userData != null) {
      NavigationService().pushReplacement(
        page: ConversationScreen.path,
        arguments: {'userData': userData},
      );
    } else {
      Get.back();
    }
    
    if (Get.isRegistered<VideoCallController>()) {
      Get.delete<VideoCallController>();
    }
  }

  void _sendCallMessage(Duration duration, bool wasConnected) {
    try {
      final minutes = duration.inMinutes;
      final seconds = duration.inSeconds % 60;
      final durationText = minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s';
      
      String messageText;
      if (wasConnected) {
        messageText = isInitiator 
          ? '📹 Video call • $durationText'
          : '📹 Video call • $durationText';
      } else {
        messageText = isInitiator 
          ? '📹 Missed video call'
          : '📹 Missed video call';
      }

      final targetId = userData?.profile.agoraUsername;
      if (targetId == null || targetId.isEmpty) {
        return;
      }
      
      final message = ChatMessage.createTxtSendMessage(
        targetId: targetId,
        content: messageText,
      );
      
      message.attributes = {
        'callType': 'video',
        'duration': duration.inSeconds,
        'wasConnected': wasConnected,
        'isCallMessage': true,
      };

      AgoraChatService.client.chatManager.sendMessage(message);
    } catch (e) {
      log('Failed to send call message: $e', name: 'VideoCallController');
    }
  }

  @override
  void onClose() {
    SoundService.instance.stopCallRingtone();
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
