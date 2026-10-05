import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';

class LiveStageSpeaker {
  final String userId;
  final String name;
  final String avatar;
  final String role; // 'host' | 'speaker'
  final bool isMuted;

  LiveStageSpeaker({
    required this.userId,
    required this.name,
    required this.avatar,
    required this.role,
    this.isMuted = false,
  });

  factory LiveStageSpeaker.fromJson(Map<String, dynamic> json) {
    final userObj = json['userId'] is Map ? json['userId'] : json;
    final pictures = userObj['pictures'] as List?;
    final firstPic = (pictures != null && pictures.isNotEmpty) ? pictures[0]['url'] : '';

    return LiveStageSpeaker(
      userId: userObj['_id']?.toString() ?? userObj['id']?.toString() ?? '',
      name: userObj['firstName'] ?? json['name'] ?? 'Speaker',
      avatar: firstPic.isNotEmpty ? firstPic : (userObj['verificationSelfie'] ?? userObj['avatar'] ?? ''),
      role: json['role'] ?? 'speaker',
      isMuted: json['isMuted'] ?? false,
    );
  }
}

class LiveStageHandRaise {
  final String userId;
  final String name;
  final String avatar;
  final DateTime requestedAt;

  LiveStageHandRaise({
    required this.userId,
    required this.name,
    required this.avatar,
    required this.requestedAt,
  });

  factory LiveStageHandRaise.fromJson(Map<String, dynamic> json) {
    final userObj = json['userId'] is Map ? json['userId'] : json;
    final pictures = userObj['pictures'] as List?;
    final firstPic = (pictures != null && pictures.isNotEmpty) ? pictures[0]['url'] : '';

    return LiveStageHandRaise(
      userId: userObj['_id']?.toString() ?? userObj['id']?.toString() ?? '',
      name: userObj['firstName'] ?? json['name'] ?? 'Craver',
      avatar: firstPic.isNotEmpty ? firstPic : (userObj['verificationSelfie'] ?? userObj['avatar'] ?? ''),
      requestedAt: json['requestedAt'] != null ? DateTime.tryParse(json['requestedAt'].toString()) ?? DateTime.now() : DateTime.now(),
    );
  }
}

class ActiveStageSummary {
  final String roomId;
  final String roomName;
  final String title;
  final String hostName;
  final String hostAvatar;
  final int listenersCount;
  final int speakersCount;

  ActiveStageSummary({
    required this.roomId,
    required this.roomName,
    required this.title,
    required this.hostName,
    required this.hostAvatar,
    required this.listenersCount,
    required this.speakersCount,
  });

  factory ActiveStageSummary.fromJson(Map<String, dynamic> json) {
    final hostObj = json['liveStageHost'] is Map ? json['liveStageHost'] : {};
    final pictures = hostObj['pictures'] as List?;
    final firstPic = (pictures != null && pictures.isNotEmpty) ? pictures[0]['url'] : '';

    return ActiveStageSummary(
      roomId: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      roomName: json['roomName'] ?? 'Live Room',
      title: json['liveStageTitle']?.toString().isNotEmpty == true ? json['liveStageTitle'] : (json['roomName'] ?? 'Live Stage'),
      hostName: hostObj['firstName'] ?? 'Host',
      hostAvatar: firstPic.isNotEmpty ? firstPic : (hostObj['verificationSelfie'] ?? hostObj['avatar'] ?? ''),
      listenersCount: json['liveStageListenersCount'] ?? 1,
      speakersCount: (json['liveStageSpeakers'] as List?)?.length ?? 1,
    );
  }
}

class LiveAudioController extends GetxController {
  final RoomsService _roomsService = Get.find<RoomsService>();

  RtcEngine? _rtcEngine;
  bool _isRtcInitialized = false;

  // Active Stage Reactive State
  final RxnString activeRoomId = RxnString(null);
  RxnString get currentRoomId => activeRoomId;
  final RxString activeRoomName = ''.obs;
  final RxString activeStageTitle = ''.obs;
  final RxnString channelName = RxnString(null);
  final RxnString rtcToken = RxnString(null);

  final RxBool isLiveActive = false.obs;
  final RxBool isHost = false.obs;
  final RxBool isBroadcaster = false.obs;
  final RxBool isMuted = false.obs;
  final RxBool isSpeakerphoneOn = true.obs;
  final RxBool isHandRaised = false.obs;
  final RxBool isMinimized = false.obs;

  final RxInt listenersCount = 1.obs;
  final RxList<LiveStageSpeaker> speakersList = <LiveStageSpeaker>[].obs;
  final RxList<LiveStageHandRaise> handRaisesList = <LiveStageHandRaise>[].obs;
  final Rx<Duration> stageDuration = Duration.zero.obs;

  // App-Wide Live Pulse
  final RxList<ActiveStageSummary> appWideActiveStages = <ActiveStageSummary>[].obs;
  Timer? _pulsePollTimer;
  Timer? _durationTimer;
  Timer? _syncStageTimer;

  @override
  void onInit() {
    super.onInit();
    _startPulsePolling();
  }

  @override
  void onClose() {
    _pulsePollTimer?.cancel();
    _durationTimer?.cancel();
    _syncStageTimer?.cancel();
    _cleanupRtc();
    super.onClose();
  }

  void _startPulsePolling() {
    checkAppWideActiveStages();
    _pulsePollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      checkAppWideActiveStages();
    });
  }

  Future<void> checkAppWideActiveStages() async {
    try {
      final ApiResponse res = await _roomsService.getActiveLiveStages();
      if (res.isSuccess && res.data != null && res.data is List) {
        final List list = res.data as List;
        appWideActiveStages.assignAll(
          list.map((item) => ActiveStageSummary.fromJson(item as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      log('Error checking app-wide live stages: $e', name: 'LiveAudioController');
    }
  }

  int? _dataStreamId;
  void Function(String emoji)? onReactionReceived;

  Future<void> _ensureRtcEngine() async {
    if (_rtcEngine != null && _isRtcInitialized) return;
    try {
      _rtcEngine = createAgoraRtcEngine();
      await _rtcEngine!.initialize(
        const RtcEngineContext(
          appId: CraveConstants.agoraAppId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      await _rtcEngine!.enableAudio();
      await _rtcEngine!.setAudioProfile(
        profile: AudioProfileType.audioProfileDefault,
        scenario: AudioScenarioType.audioScenarioGameStreaming,
      );

      await _rtcEngine!.setDefaultAudioRouteToSpeakerphone(true);
      await _rtcEngine!.setEnableSpeakerphone(isSpeakerphoneOn.value);
      await _rtcEngine!.adjustPlaybackSignalVolume(100);

      _rtcEngine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) async {
            log('Agora Live Stage Joined channel: ${connection.channelId}', name: 'LiveAudioController');
            try {
              _dataStreamId = await _rtcEngine!.createDataStream(
                const DataStreamConfig(syncWithAudio: false, ordered: false),
              );
              log('Agora Live Stage data stream created: $_dataStreamId', name: 'LiveAudioController');
            } catch (e) {
              log('Error creating data stream: $e', name: 'LiveAudioController');
            }
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) async {
            log('Remote user joined stage audio: $remoteUid', name: 'LiveAudioController');
            try {
              await _rtcEngine?.muteRemoteAudioStream(uid: remoteUid, mute: false);
              await _rtcEngine?.adjustUserPlaybackSignalVolume(uid: remoteUid, volume: 100);
            } catch (e) {
              // ignore
            }
          },
          onStreamMessage: (RtcConnection connection, int remoteUid, int streamId, Uint8List data, int length, int sentTs) {
            try {
              final str = utf8.decode(data);
              final map = jsonDecode(str) as Map<String, dynamic>;
              if (map['type'] == 'reaction') {
                final emoji = map['emoji']?.toString();
                if (emoji != null && emoji.isNotEmpty) {
                  onReactionReceived?.call(emoji);
                }
              }
            } catch (e) {
              log('Error decoding stream message: $e', name: 'LiveAudioController');
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            log('Remote user left stage audio: $remoteUid', name: 'LiveAudioController');
          },
          onError: (ErrorCodeType err, String msg) {
            log('Agora error: $err - $msg', name: 'LiveAudioController');
          },
        ),
      );

      _isRtcInitialized = true;
    } catch (e, st) {
      log('Failed to init Agora RTC: $e', name: 'LiveAudioController', stackTrace: st);
    }
  }

  Future<void> sendLiveReaction(String emoji) async {
    if (_rtcEngine == null) return;
    try {
      final wasAudience = !isBroadcaster.value && !isHost.value;
      if (wasAudience) {
        // Temporarily promote client role so Agora native engine permits sending data stream messages
        await _rtcEngine!.setClientRole(
          role: ClientRoleType.clientRoleBroadcaster,
          options: const ClientRoleOptions(
            audienceLatencyLevel: AudienceLatencyLevelType.audienceLatencyLevelUltraLowLatency,
          ),
        );
      }

      if (_dataStreamId == null) {
        _dataStreamId = await _rtcEngine!.createDataStream(
          const DataStreamConfig(syncWithAudio: false, ordered: false),
        );
      }
      if (_dataStreamId != null) {
        final payload = jsonEncode({'type': 'reaction', 'emoji': emoji});
        final bytes = Uint8List.fromList(utf8.encode(payload));
        await _rtcEngine!.sendStreamMessage(
          streamId: _dataStreamId!,
          data: bytes,
          length: bytes.length,
        );
      }

      if (wasAudience) {
        // Restore audience role immediately
        await _rtcEngine!.setClientRole(role: ClientRoleType.clientRoleAudience);
      }
    } catch (e) {
      log('Error sending stream message reaction: $e', name: 'LiveAudioController');
    }
  }

  Future<void> _cleanupRtc() async {
    try {
      _dataStreamId = null;
      if (_rtcEngine != null) {
        await _rtcEngine!.leaveChannel();
        await _rtcEngine!.release();
        _rtcEngine = null;
        _isRtcInitialized = false;
      }
    } catch (e) {
      log('Error cleaning up RTC: $e', name: 'LiveAudioController');
    }
  }

  /// Start Live Stage (Host)
  Future<bool> startLiveStage(String roomId, String roomName, String title) async {
    try {
      showLoading();
      final ApiResponse res = await _roomsService.startLiveStage(roomId, title);
      hideLoading();

      if (!res.isSuccess || res.data == null) {
        showError((res.message != null && res.message!.isNotEmpty) ? res.message! : 'Failed to start Live Stage');
        return false;
      }

      final data = res.data as Map<String, dynamic>;
      activeRoomId.value = roomId;
      activeRoomName.value = roomName;
      activeStageTitle.value = data['title'] ?? title;
      channelName.value = data['channelName'] ?? 'live_stage_$roomId';
      rtcToken.value = data['token'];

      isHost.value = true;
      isBroadcaster.value = true;
      isMuted.value = false;
      isLiveActive.value = true;
      isMinimized.value = false;
      listenersCount.value = 1;

      // Parse speakers
      if (data['speakers'] != null) {
        final list = data['speakers'] as List;
        speakersList.assignAll(list.map((s) => LiveStageSpeaker.fromJson(s)).toList());
      }

      await _ensureRtcEngine();
      if (_rtcEngine != null) {
        await _rtcEngine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
        await _rtcEngine!.muteLocalAudioStream(false);
        await _rtcEngine!.joinChannel(
          token: rtcToken.value ?? '',
          channelId: channelName.value ?? '',
          uid: 0,
          options: const ChannelMediaOptions(
            channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            autoSubscribeAudio: true,
          ),
        );
      }

      _startDurationTimer();
      _startStageSync(roomId);
      checkAppWideActiveStages();

      SoundService.instance.playBroadcastSound();
      showSuccess('🔥 You are now LIVE on mic!');
      return true;
    } catch (e, st) {
      hideLoading();
      log('Error starting live stage: $e', name: 'LiveAudioController', stackTrace: st);
      showError('An error occurred starting Live Stage: $e');
      return false;
    }
  }

  /// Join Live Stage as Listener / Speaker
  Future<bool> joinLiveStage(String roomId, String roomName) async {
    try {
      showLoading();
      final ApiResponse res = await _roomsService.joinLiveStage(roomId);
      hideLoading();

      if (!res.isSuccess || res.data == null) {
        showError((res.message != null && res.message!.isNotEmpty) ? res.message! : 'Live stage is not currently active');
        return false;
      }

      final data = res.data as Map<String, dynamic>;
      activeRoomId.value = roomId;
      activeRoomName.value = roomName;
      activeStageTitle.value = data['title'] ?? '$roomName Live Stage';
      channelName.value = data['channelName'] ?? 'live_stage_$roomId';
      rtcToken.value = data['token'];

      final String role = data['userRole'] ?? 'listener';
      isHost.value = role == 'host';
      isBroadcaster.value = role == 'host' || role == 'speaker';
      isMuted.value = !isBroadcaster.value;
      isLiveActive.value = true;
      isMinimized.value = false;
      listenersCount.value = data['listenersCount'] ?? 1;

      // Sync speakers & hand raises
      if (data['speakers'] != null) {
        final list = data['speakers'] as List;
        speakersList.assignAll(list.map((s) => LiveStageSpeaker.fromJson(s)).toList());
      }
      if (data['handRaises'] != null) {
        final list = data['handRaises'] as List;
        handRaisesList.assignAll(list.map((h) => LiveStageHandRaise.fromJson(h)).toList());
      }

      await _ensureRtcEngine();
      if (_rtcEngine != null) {
        final clientRole = isBroadcaster.value
            ? ClientRoleType.clientRoleBroadcaster
            : ClientRoleType.clientRoleAudience;

        await _rtcEngine!.setClientRole(role: clientRole);
        if (!isBroadcaster.value) {
          await _rtcEngine!.muteLocalAudioStream(true);
        }

        await _rtcEngine!.joinChannel(
          token: rtcToken.value ?? '',
          channelId: channelName.value ?? '',
          uid: 0,
          options: ChannelMediaOptions(
            channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
            clientRoleType: clientRole,
            autoSubscribeAudio: true,
          ),
        );
      }

      _startDurationTimer();
      _startStageSync(roomId);
      checkAppWideActiveStages();

      SoundService.instance.playBroadcastSound();
      return true;
    } catch (e, st) {
      hideLoading();
      log('Error joining live stage: $e', name: 'LiveAudioController', stackTrace: st);
      showError('Failed to join live stage: $e');
      return false;
    }
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    stageDuration.value = Duration.zero;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      stageDuration.value += const Duration(seconds: 1);
    });
  }

  void _startStageSync(String roomId) {
    _syncStageTimer?.cancel();
    _syncStageTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!isLiveActive.value || activeRoomId.value == null) return;
      try {
        final ApiResponse res = await _roomsService.getLiveStageInfo(roomId);
        if (res.isSuccess && res.data != null) {
          final data = res.data as Map<String, dynamic>;
          if (data['isLiveStageActive'] == false) {
            // Stage was ended by host
            showError('The live stage has ended.');
            leaveLiveStage(shouldNotifyBackend: false);
            return;
          }

          listenersCount.value = data['listenersCount'] ?? listenersCount.value;

          if (data['speakers'] != null) {
            final list = data['speakers'] as List;
            speakersList.assignAll(list.map((s) => LiveStageSpeaker.fromJson(s)).toList());

            // Check if current user was promoted to speaker
            final myUserId = Get.isRegistered<UserData>() ? Get.find<UserData>().id : '';
            final amISpeaker = speakersList.any((s) => s.userId == myUserId);
            if (amISpeaker && !isBroadcaster.value) {
              isBroadcaster.value = true;
              isHandRaised.value = false;
              if (_rtcEngine != null) {
                await _rtcEngine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
                await _rtcEngine!.muteLocalAudioStream(false);
              }
              showSuccess('🎤 You were invited to speak on stage!');
            }
          }

          if (data['handRaises'] != null) {
            final list = data['handRaises'] as List;
            if (isHost.value && list.length > handRaisesList.length) {
              SoundService.instance.playRaiseHandSound();
            }
            handRaisesList.assignAll(list.map((h) => LiveStageHandRaise.fromJson(h)).toList());
          }
        }
      } catch (e) {
        log('Error syncing live stage info: $e', name: 'LiveAudioController');
      }
    });
  }

  /// Toggle Microphone Mute
  Future<void> toggleMute() async {
    if (!isBroadcaster.value) return;
    try {
      final newMute = !isMuted.value;
      isMuted.value = newMute;
      if (_rtcEngine != null) {
        await _rtcEngine!.muteLocalAudioStream(newMute);
      }
      if (activeRoomId.value != null) {
        await _roomsService.toggleStageMute(activeRoomId.value!, newMute);
      }
    } catch (e) {
      log('Error toggling mute: $e', name: 'LiveAudioController');
    }
  }

  /// Toggle Speakerphone output
  Future<void> toggleSpeakerphone() async {
    try {
      final newSpeaker = !isSpeakerphoneOn.value;
      isSpeakerphoneOn.value = newSpeaker;
      if (_rtcEngine != null) {
        await _rtcEngine!.setEnableSpeakerphone(newSpeaker);
      }
    } catch (e) {
      log('Error toggling speaker: $e', name: 'LiveAudioController');
    }
  }

  /// Raise Hand to Speak
  Future<void> raiseHand() async {
    if (activeRoomId.value == null || isBroadcaster.value) return;
    try {
      final ApiResponse res = await _roomsService.raiseHandLiveStage(activeRoomId.value!);
      if (res.isSuccess) {
        isHandRaised.value = true;
        SoundService.instance.playRaiseHandSound();
        showSuccess('✋ Hand raised! The host will bring you up to speak.');
      }
    } catch (e) {
      showError('Failed to raise hand: $e');
    }
  }

  /// Host manages hand raises (accept/reject)
  Future<void> handleHandAction(String targetUserId, String action) async {
    if (activeRoomId.value == null || !isHost.value) return;
    try {
      final ApiResponse res = await _roomsService.handleHandActionLiveStage(
        activeRoomId.value!,
        targetUserId,
        action,
      );
      if (res.isSuccess && res.data != null) {
        final data = res.data as Map<String, dynamic>;
        if (data['speakers'] != null) {
          final list = data['speakers'] as List;
          speakersList.assignAll(list.map((s) => LiveStageSpeaker.fromJson(s)).toList());
        }
        if (data['handRaises'] != null) {
          final list = data['handRaises'] as List;
          handRaisesList.assignAll(list.map((h) => LiveStageHandRaise.fromJson(h)).toList());
        }
        showSuccess(action == 'accept' ? 'Speaker brought onto stage' : 'Hand request dismissed');
      }
    } catch (e) {
      showError('Action failed: $e');
    }
  }

  /// Leave Live Stage
  Future<void> leaveLiveStage({bool shouldNotifyBackend = true}) async {
    try {
      _durationTimer?.cancel();
      _syncStageTimer?.cancel();

      if (shouldNotifyBackend && activeRoomId.value != null) {
        await _roomsService.leaveLiveStage(activeRoomId.value!);
      }

      if (_rtcEngine != null) {
        await _rtcEngine!.leaveChannel();
      }

      isLiveActive.value = false;
      isHost.value = false;
      isBroadcaster.value = false;
      isMuted.value = false;
      isHandRaised.value = false;
      isMinimized.value = false;
      activeRoomId.value = null;
      speakersList.clear();
      handRaisesList.clear();

      checkAppWideActiveStages();
    } catch (e) {
      log('Error leaving live stage: $e', name: 'LiveAudioController');
    }
  }

  /// Host Ends Live Stage
  Future<void> endLiveStage() async {
    if (activeRoomId.value == null) return;
    try {
      showLoading();
      await _roomsService.endLiveStage(activeRoomId.value!);
      hideLoading();
      await leaveLiveStage(shouldNotifyBackend: false);
      showSuccess('Live stage broadcast ended');
    } catch (e) {
      hideLoading();
      showError('Failed to end live stage: $e');
    }
  }

  void toggleMinimize() {
    isMinimized.value = !isMinimized.value;
  }
}
