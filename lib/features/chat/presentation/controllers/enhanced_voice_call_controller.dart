import 'dart:async';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

enum CallState {
  connecting,
  ringing,
  connected,
  ended,
  failed,
  declined,
  busy,
  timeout
}

class EnhancedVoiceCallController extends GetxController {
  final PotentialMatch userData;
  final bool isInitiator;
  final String? initialCallId;
  final String? overrideChannelName;
  final String? overrideToken;

  EnhancedVoiceCallController({
    required this.userData,
    required this.isInitiator,
    this.initialCallId,
    this.overrideChannelName,
    this.overrideToken,
  });

  final ChatService _chatService = Get.find<ChatService>();
  late final RtcEngine _agoraEngine;
  
  final Rx<CallState> callState = CallState.connecting.obs;
  final Rx<Duration> elapsedTime = Duration.zero.obs;
  final RxBool isMuted = false.obs;
  final RxBool isSpeaker = false.obs;
  final RxBool isLocalJoined = false.obs;
  final RxBool isRemoteJoined = false.obs;
  final RxString statusMessage = 'Connecting...'.obs;

  Timer? _timer;
  Timer? _timeoutTimer;
  String? _channelName;
  String? _token;
  String? _callId;
  bool _hasEnded = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initCall());
  }

  Future<void> _initCall() async {
    try {
      _callId = initialCallId ?? _generateCallId();
      
      if (overrideChannelName != null && overrideToken != null) {
        _channelName = overrideChannelName;
        _token = overrideToken;
      } else {
        await _fetchRtcCredentials();
      }

      await _initializeAgoraEngine();
      
      if (isInitiator) {
        await _sendCallInvitation();
        _startTimeoutTimer();
      }
      
      await _joinChannel();
    } catch (e) {
      log('Call initialization failed: $e');
      _updateCallState(CallState.failed, 'Failed to start call');
    }
  }

  String _generateCallId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${AgoraChatService.client.currentUserId ?? ''}';
  }

  Future<void> _fetchRtcCredentials() async {
    try {
      final response = await _chatService.fetchRtcToken(userData.id);
      if (!response.isSuccess) {
        throw Exception(response.message ?? 'Failed to fetch RTC token');
      }

      final tokenData = response.data;
      if (tokenData is Map) {
        final map = Map<String, dynamic>.from(tokenData);
        _token = map['token']?.toString();
        _channelName = map['channelName']?.toString();
      }

      if (_token?.isEmpty ?? true || (_channelName?.isEmpty ?? true)) {
        throw Exception('Invalid RTC credentials');
      }
    } catch (e) {
      log('Error fetching RTC credentials: $e');
      rethrow;
    }
  }

  Future<void> _initializeAgoraEngine() async {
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

    _registerEventHandlers();
  }

  void _registerEventHandlers() {
    _agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          log('Local user joined channel');
          isLocalJoined.value = true;
          if (isInitiator) {
            _updateCallState(CallState.ringing, 'Calling...');
          } else {
            _updateCallState(CallState.connecting, 'Connecting...');
          }
        },
        onUserJoined: (connection, uid, elapsed) {
          log('Remote user joined: $uid');
          isRemoteJoined.value = true;
          _updateCallState(CallState.connected, 'Connected');
          _startCallTimer();
          _cancelTimeoutTimer();
        },
        onUserOffline: (connection, uid, reason) {
          log('Remote user left: $uid, reason: $reason');
          isRemoteJoined.value = false;
          if (callState.value == CallState.connected) {
            _updateCallState(CallState.ended, 'Call ended');
          } else {
            _updateCallState(CallState.declined, 'Call declined');
          }
          _scheduleCallEnd();
        },
        onError: (error, message) {
          log('Agora error: $error - $message');
          _updateCallState(CallState.failed, 'Connection error');
          _scheduleCallEnd();
        },
        onLeaveChannel: (connection, stats) {
          log('Left channel');
          isLocalJoined.value = false;
          isRemoteJoined.value = false;
          _stopCallTimer();
        },
        onConnectionStateChanged: (connection, state, reason) {
          log('Connection state changed: $state, reason: $reason');
          if (state == ConnectionStateType.connectionStateFailed) {
            _updateCallState(CallState.failed, 'Connection failed');
            _scheduleCallEnd();
          }
        },
      ),
    );
  }

  Future<void> _sendCallInvitation() async {
    if (!isInitiator) return;

    final agoraId = userData.profile.agoraUsername;
    if (agoraId.isEmpty) return;

    final attributes = {
      'callId': _callId,
      'channelName': _channelName,
      'token': _token,
      'callType': 'voice',
      'timestamp': DateTime.now().toIso8601String(),
      'caller': {
        'agoraUsername': AgoraChatService.client.currentUserId ?? '',
        'firstName': 'Caller', // Get from user data
        'avatar': null,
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
      log('Call invitation sent to $agoraId');
    } catch (e) {
      log('Failed to send call invitation: $e');
    }
  }

  Future<void> _joinChannel() async {
    try {
      await _agoraEngine.joinChannel(
        token: _token ?? '',
        channelId: _channelName!,
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );
    } catch (e) {
      log('Failed to join channel: $e');
      _updateCallState(CallState.failed, 'Failed to join call');
    }
  }

  void _updateCallState(CallState state, String message) {
    callState.value = state;
    statusMessage.value = message;
    log('Call state updated: $state - $message');
  }

  void _startCallTimer() {
    _stopCallTimer();
    elapsedTime.value = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedTime.value += const Duration(seconds: 1);
    });
  }

  void _stopCallTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _startTimeoutTimer() {
    _timeoutTimer = Timer(const Duration(seconds: 30), () {
      if (!isRemoteJoined.value) {
        _updateCallState(CallState.timeout, 'No answer');
        endCall();
      }
    });
  }

  void _cancelTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
  }

  void _scheduleCallEnd() {
    Future.delayed(const Duration(seconds: 2), endCall);
  }

  // Public methods for call control
  void toggleMute() {
    isMuted.toggle();
    _agoraEngine.muteLocalAudioStream(isMuted.value);
  }

  void toggleSpeaker() {
    isSpeaker.toggle();
    _agoraEngine.setEnableSpeakerphone(isSpeaker.value);
  }

  void acceptCall() {
    if (!isInitiator && callState.value == CallState.ringing) {
      _sendCallResponse('voice_call_accept');
      _updateCallState(CallState.connecting, 'Connecting...');
    }
  }

  void declineCall() {
    _sendCallResponse('voice_call_decline');
    _updateCallState(CallState.declined, 'Call declined');
    endCall();
  }

  void _sendCallResponse(String action) {
    final message = ChatMessage.createCmdSendMessage(
      targetId: userData.profile.agoraUsername,
      action: action,
      deliverOnlineOnly: false,
    );
    message.attributes = {'callId': _callId};

    AgoraChatService.client.chatManager.sendMessage(message).catchError((e) {
      log('Failed to send call response: $e');
    });
  }

  void endCall() {
    if (_hasEnded) return;
    _hasEnded = true;

    _stopCallTimer();
    _cancelTimeoutTimer();

    // Send cancel message if initiator and call not connected
    if (isInitiator && !isRemoteJoined.value && _callId != null) {
      _sendCallResponse('voice_call_cancel');
    }

    // Clean up Agora resources
    _cleanupAgoraResources();

    // Update UI state
    if (callState.value != CallState.declined && callState.value != CallState.timeout) {
      _updateCallState(CallState.ended, 'Call ended');
    }

    // Navigate back
    Future.delayed(const Duration(milliseconds: 500), () {
      if (Get.isRegistered<EnhancedVoiceCallController>()) {
        Get.back();
      }
    });
  }

  Future<void> _cleanupAgoraResources() async {
    try {
      await _agoraEngine.leaveChannel();
      await _agoraEngine.release();
    } catch (e) {
      log('Error cleaning up Agora resources: $e');
    }
  }

  String get formattedElapsedTime {
    final duration = elapsedTime.value;
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void onClose() {
    if (!_hasEnded) {
      endCall();
    }
    super.onClose();
  }
}