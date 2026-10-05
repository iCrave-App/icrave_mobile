import 'dart:async';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_invitation_controller.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';

class VoiceCallController extends GetxController {
  VoiceCallController({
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

  PotentialMatch userData;
  final bool isInitiator;

  final ChatService _chatService = Get.find<ChatService>();
  final VoiceCallInvitationController? _invitationController =
      Get.isRegistered<VoiceCallInvitationController>()
          ? Get.find<VoiceCallInvitationController>()
          : null;

  late final RtcEngine _agoraEngine;
  final Rx<Duration> elapsedTime = Duration.zero.obs;
  final RxBool isMuted = false.obs;
  final RxBool isSpeaker = false.obs;
  final RxString callState = 'Connecting…'.obs;
  final RxBool isLocalJoined = false.obs;
  final RxBool isRemoteJoined = false.obs;

  Timer? _timer;
  Timer? _reconnectTimer;

  String? _channelName;
  String? _token;
  String? _callId;
  bool _hasEnded = false;
  int _retryCount = 0;

  static const int _maxRetries = 3;
  static const int _reconnectInterval = 5; // seconds

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAgora());
  }

  Future<void> _initAgora() async {
    try {
      final targetUserId = userData.profile.id.isNotEmpty
          ? userData.profile.id
          : (userData.matchUserId.isNotEmpty ? userData.matchUserId : userData.id);

      if (userData.profile.agoraUsername.isEmpty && targetUserId.isNotEmpty) {
        try {
          if (Get.isRegistered<MatchesService>()) {
            final matchesService = Get.find<MatchesService>();
            final profileRes = await matchesService.getUserProfile(targetUserId);
            if (profileRes.isSuccess && profileRes.data != null) {
              final resolvedAgora = profileRes.data['agoraUsername']?.toString() ?? '';
              if (resolvedAgora.isNotEmpty) {
                userData = userData.copyWith(
                  profile: userData.profile.copyWith(agoraUsername: resolvedAgora),
                );
              }
            }
          }
        } catch (e) {
          log('Error resolving agoraUsername in VoiceCallController: $e');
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

      await _agoraEngine.enableAudio();
      await _agoraEngine.setAudioProfile(
        profile: AudioProfileType.audioProfileDefault,
        scenario: AudioScenarioType.audioScenarioMeeting,
      );

      await _agoraEngine.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );

      _registerHandlers();
      if (isInitiator) {
        _callId =
            '${DateTime.now().millisecondsSinceEpoch}_${AgoraChatService.client.currentUserId ?? ''}';
        await _sendCallInvite();
      }
      await _joinChannel();
    } catch (e, stackTrace) {
      log('Voice call initialisation failed: $e',
          name: 'VoiceCallController', stackTrace: stackTrace);
      callState.value = 'Failed to start call';
      endCall();
    }
  }

  Future<void> _fetchRtcToken(String receiverId) async {
    showLoading();
    try {
      final ApiResponse response = await _chatService.fetchRtcToken(receiverId);
      if (!response.isSuccess) {
        throw Exception(response.message ?? 'Failed to fetch RTC token');
      }

      final tokenData = response.data;
      if (tokenData is Map) {
        final map = Map<String, dynamic>.from(tokenData as Map);
        _token = map['token']?.toString();
        _channelName = map['channelName']?.toString();
      } else if (tokenData is String) {
        _token = tokenData;
        _channelName = receiverId;
      }

      if ((_token ?? '').isEmpty || (_channelName ?? '').isEmpty) {
        throw Exception('Invalid RTC token response');
      }
    } catch (e, stackTrace) {
      log('Error fetching RTC token: $e',
          name: 'VoiceCallController', stackTrace: stackTrace);
      showError('Unable to start call. Please try again.');
      rethrow;
    } finally {
      hideLoading();
    }
  }

  Future<void> _sendCallInvite() async {
    if (!isInitiator) {
      return;
    }

    final agoraId = userData.profile.agoraUsername;
    if (agoraId.isEmpty) {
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
      'matchId': userData.id,
      'calleeAgoraUsername': agoraId,
      'timestamp': DateTime.now().toIso8601String(),
      'callType': 'voice',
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
      action: 'voice_call_invite',
      deliverOnlineOnly: false,
    );
    message.attributes = attributes;
    try {
      await AgoraChatService.client.chatManager.sendMessage(message);
    } catch (e) {
      log('Failed to send voice call invite: $e', name: 'VoiceCallController');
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
        },
        onUserJoined: (_, uid, __) {
          log('Remote user joined: $uid', name: 'VoiceCallController');
          SoundService.instance.stopCallRingtone();
          isRemoteJoined.value = true;
          callState.value = 'Connected';
          _startTimer();
        },
        onUserOffline: (_, uid, __) {
          log('Remote user left: $uid', name: 'VoiceCallController');
          isRemoteJoined.value = false;
          callState.value = 'Participant left';
          _scheduleCallEnd();
        },
        onError: (error, message) {
          log('Agora error $error: $message', name: 'VoiceCallController');
          callState.value = 'Connection error';
          _scheduleCallEnd();
        },
        onLeaveChannel: (_, __) {
          log('Left channel', name: 'VoiceCallController');
          isLocalJoined.value = false;
          isRemoteJoined.value = false;
          _stopTimer();
        },
        onConnectionStateChanged: (connection, state, reason) {
          if (state == ConnectionStateType.connectionStateReconnecting) {
            _handleConnectionLost();
          } else if (state == ConnectionStateType.connectionStateConnected) {
            _reconnectTimer?.cancel();
            callState.value =
                isRemoteJoined.value ? 'Connected' : 'Waiting for participant…';
          }
        },
      ),
    );
  }

  Future<void> _joinChannel() async {
    try {
      await _agoraEngine.joinChannel(
        token: _token ?? "",
        channelId: _channelName!,
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );
    } catch (e) {
      log('Failed to join channel: $e', name: 'VoiceCallController');
      callState.value = 'Unable to join channel';
      endCall();
    }
  }

  void toggleMute() {
    isMuted.toggle();
    _agoraEngine.muteLocalAudioStream(isMuted.value);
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
      const Duration(seconds: _reconnectInterval),
      (timer) async {
        if (_retryCount >= _maxRetries) {
          _handleReconnectFailure();
          timer.cancel();
          return;
        }

        _retryCount++;
        log('Reconnection attempt $_retryCount', name: 'VoiceCallController');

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
      callState.value =
          isRemoteJoined.value ? 'Connected' : 'Waiting for participant…';
    } catch (e) {
      log('Reconnect failed: $e', name: 'VoiceCallController');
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
        await _agoraEngine.release();
      } catch (_) {}
    }();

    if (isInitiator && !isRemoteJoined.value && _callId != null) {
      _invitationController?.cancelInvite(
        userData.profile.agoraUsername,
        _callId!,
      );
    }

    _sendCallMessage(duration, wasConnected);

    Get.until((route) =>
        route.settings.name == ConversationScreen.path || route.isFirst);
    
    if (Get.isRegistered<VoiceCallController>()) {
      Get.delete<VoiceCallController>();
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
          ? '📞 Voice call • $durationText'
          : '📞 Voice call • $durationText';
      } else {
        messageText = isInitiator 
          ? '📞 Missed voice call'
          : '📞 Missed voice call';
      }

      final message = ChatMessage.createTxtSendMessage(
        targetId: userData.profile.agoraUsername,
        content: messageText,
      );
      
      message.attributes = {
        'callType': 'voice',
        'duration': duration.inSeconds,
        'wasConnected': wasConnected,
        'isCallMessage': true,
      };

      AgoraChatService.client.chatManager.sendMessage(message);
    } catch (e) {
      log('Failed to send call message: $e', name: 'VoiceCallController');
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
        _agoraEngine.release();
      } catch (_) {}
    }
    super.onClose();
  }
}
