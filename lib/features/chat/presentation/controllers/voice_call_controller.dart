import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class VoiceCallController extends GetxController {
  late String channelName;
  late String token;
  late bool isInitiator;

  final ChatService _chatService = Get.find<ChatService>();
  late RtcEngine _agoraEngine;

  final _users = <int>[].obs;
  final Rx<Duration> elapsedTime = Duration.zero.obs;
  final RxBool isMuted = false.obs;
  final RxBool isSpeaker = false.obs;
  final RxString callState = "Connecting...".obs;
  final RxBool hasConnected = false.obs;

  // retry
  late int _retryCount = 0;
  Timer? _reconnectTimer;
  Timer? _timer;
  final int _maxRetries = 3;
  final int _reconnectInterval = 5;

  int? _remoteUid;
  final PotentialMatch userData;

  VoiceCallController({required this.userData, required this.isInitiator});

  @override
  void onInit() {
    super.onInit();
      WidgetsBinding.instance.addPostFrameCallback((_) {
    _initAgora();
  });
  }

 fetchVoiceRtcToken(String receiverId) async {
  debugPrint("FETCHING RTC TOKEN...");
  
  // ✅ Delay showing loading dialog until after build
  Future.microtask(() => showLoading());

  try {
    ApiResponse response = await _chatService.fetchRtcToken(receiverId);
    debugPrint("API RESPONSE: ${response.data}");

    if (response.isSuccess) {
      token = response.data["token"];
      channelName = response.data["channelName"];
      debugPrint("TOKEN: $token");
      debugPrint("CHANNEL: $channelName");
    } else {
      showError(response.message ?? "Error Occurred");
      throw Exception("Failed to fetch token");
    }
  } catch (e, s) {
    debugPrint("ERROR FETCHING TOKEN: $e");
    debugPrint("$s");
    showError("An error occurred: $e");
    throw Exception("Failed to fetch token: $e");
  } finally {
    // ✅ Delay closing dialog to avoid Navigator issues
    Future.microtask(() {
      if (Get.isOverlaysOpen) {
        NavigationService().pop();
      }
    });
  }
}

  Future<void> _initAgora() async {
    try {
      await fetchVoiceRtcToken(userData.id);
      _agoraEngine = createAgoraRtcEngine();
      await _agoraEngine.initialize(const RtcEngineContext(
        appId: CraveConstants.agoraAppId,
      ));
      _registerHandlers();
      await _agoraEngine.enableAudio();
      await _agoraEngine.setClientRole(
          role: ClientRoleType.clientRoleBroadcaster);
      await _joinChannel(token);
    } catch (e) {
      callState.value = "Failed to initialize call: ${e.toString()}";
      endCall();
    }
  }

  void _registerHandlers() {
    _agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (_, __) {
          callState.value = "Waiting for participant...";
          hasConnected.value = true;
          if (!isInitiator) _startTimer();
        },
        onUserJoined: (_, uid, __) {
          _users.add(uid);
          _remoteUid = uid;
          if (isInitiator) _startTimer();
          callState.value = "Connected";
        },
        onUserOffline: (_, uid, __) {
          _users.remove(uid);
          endCall();
        },
        onError: (err, msg) {
          callState.value = "Error: $msg";
          endCall();
        },
        onLeaveChannel: (_, __) {
          hasConnected.value = false;
          _users.clear();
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
      ),
    );
  }

  Future<void> _joinChannel(String token) async {
    try {
      await _agoraEngine.joinChannel(
        token: token,
        channelId: channelName,
        uid: 0,
        options: const ChannelMediaOptions(),
      );
    } catch (e) {
      callState.value = "Failed to join channel: ${e.toString()}";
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
    _agoraEngine.muteLocalAudioStream(isMuted.value);
  }

  void toggleSpeaker() {
    isSpeaker.toggle();
    _agoraEngine.setEnableSpeakerphone(isSpeaker.value);
  }

  void endCall() {
    _timer?.cancel();
    _agoraEngine.leaveChannel();
    Get.back();
  }

  @override
  void onClose() {
    _reconnectTimer?.cancel();
    _timer?.cancel();
    _agoraEngine.release();
    super.onClose();
  }


  /*


// Join a call
  void joinVoiceCall(PotentialMatch user) {
    NavigationService().push(
      page: VoiceOngoingScreen.path,
      arguments: {
        'userData': user,
        'isInitiator': false,
      },
    );
  }
  */

  void _handleConnectionLost() {
    callState.value = "Reconnecting...";
    _retryCount = 0;

    if (_reconnectTimer?.isActive ?? false) {
      _reconnectTimer?.cancel();
    }

    _reconnectTimer =
        Timer.periodic(Duration(seconds: _reconnectInterval), (timer) async {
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
      await _agoraEngine.leaveChannel();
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
