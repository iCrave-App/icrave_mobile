import 'dart:async';
import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

enum SpeedDateState { idle, queueing, matched, callEnded, mutualReveal, timeout }

class SpeedPartnerInfo {
  final String id;
  final String firstName;
  final String avatar;
  final String bio;
  final int age;
  final String address;
  final String agoraUsername;

  SpeedPartnerInfo({
    required this.id,
    required this.firstName,
    required this.avatar,
    required this.bio,
    required this.age,
    required this.address,
    this.agoraUsername = '',
  });

  factory SpeedPartnerInfo.fromJson(Map<String, dynamic> json) {
    return SpeedPartnerInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['firstName'] ?? 'Anonymous Craver',
      avatar: json['avatar'] ?? '',
      bio: json['bio'] ?? '',
      age: json['age'] ?? 25,
      address: json['address'] ?? '',
      agoraUsername: json['agoraUsername']?.toString() ?? '',
    );
  }
}

class SpeedDateRouletteController extends GetxController {
  final Api _api = Get.find<Api>();

  final Rx<SpeedDateState> state = SpeedDateState.idle.obs;
  final RxString channelId = ''.obs;
  final RxString token = ''.obs;
  final RxInt remainingSeconds = 180.obs;
  final RxInt searchRemainingSeconds = 45.obs;
  final RxBool isMuted = false.obs;
  final RxBool isSpeakerphone = true.obs;

  final Rxn<SpeedPartnerInfo> partner = Rxn<SpeedPartnerInfo>(null);
  final RxList<String> icebreakers = <String>[].obs;
  final RxInt currentIcebreakerIndex = 0.obs;

  final RxBool myDecision = false.obs;
  final RxBool partnerDecision = false.obs;
  final RxBool bothRevealed = false.obs;
  final RxBool hasSubmittedDecision = false.obs;

  // Craving Hour & Rush Status
  final RxBool isRushActive = false.obs;
  final RxString rushHeadline = ''.obs;
  final RxString rushDescription = ''.obs;
  final RxInt activeQueueCount = 0.obs;
  final RxString rushMultiplier = ''.obs;
  Timer? _rushPollTimer;

  // Real-Time Audio Volume Levels (0.0 to 1.0)
  final RxDouble localVolumeLevel = 0.0.obs;
  final RxDouble partnerVolumeLevel = 0.0.obs;

  RtcEngine? _agoraEngine;
  Timer? _countdownTimer;
  Timer? _searchCountdownTimer;
  Timer? _queuePollTimer;
  Timer? _sessionPollTimer;

  @override
  void onInit() {
    super.onInit();
    fetchRushStatus();
    _rushPollTimer = Timer.periodic(const Duration(seconds: 30), (_) => fetchRushStatus());
  }

  @override
  void onClose() {
    _cleanup();
    _rushPollTimer?.cancel();
    super.onClose();
  }

  void _cleanup() {
    _countdownTimer?.cancel();
    _searchCountdownTimer?.cancel();
    _queuePollTimer?.cancel();
    _sessionPollTimer?.cancel();
    localVolumeLevel.value = 0.0;
    partnerVolumeLevel.value = 0.0;
    _leaveAgora();
  }

  Future<void> fetchRushStatus() async {
    try {
      final response = await _api.dio.get(CraveEndpoints.speedDateRushStatus);
      final responseData = response.data;
      if (responseData != null && responseData['data'] != null) {
        final d = responseData['data'];
        isRushActive.value = d['isRushActive'] == true;
        rushHeadline.value = d['headline'] ?? '';
        rushDescription.value = d['description'] ?? '';
        activeQueueCount.value = (d['activeQueueCount'] as num?)?.toInt() ?? 0;
        rushMultiplier.value = d['multiplier'] ?? '';
      }
    } catch (e) {
      log('Error fetching speed rush status: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// Start Speed Dating Queue with 45-second timeout
  Future<void> startQueue() async {
    state.value = SpeedDateState.queueing;
    hasSubmittedDecision.value = false;
    bothRevealed.value = false;
    myDecision.value = false;
    partnerDecision.value = false;
    currentIcebreakerIndex.value = 0;
    remainingSeconds.value = 180;
    searchRemainingSeconds.value = 45;

    _cleanup();

    _searchCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (searchRemainingSeconds.value > 0) {
        searchRemainingSeconds.value -= 1;
      } else {
        timer.cancel();
        _handleQueueTimeout();
      }
    });

    await _pollQueue();
    _queuePollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (state.value == SpeedDateState.queueing) {
        _pollQueue();
      }
    });
  }

  Future<void> _handleQueueTimeout() async {
    _queuePollTimer?.cancel();
    _searchCountdownTimer?.cancel();
    state.value = SpeedDateState.timeout;
    try {
      await _api.dio.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving queue on timeout: $e', name: 'SpeedDateRouletteController');
    }
  }

  Future<void> _pollQueue() async {
    try {
      final response = await _api.dio.post(CraveEndpoints.speedDateQueue);
      final responseBody = response.data;
      if (responseBody != null && responseBody['data'] != null) {
        final data = responseBody['data'];
        if (data['status'] == 'matched') {
          _queuePollTimer?.cancel();
          _searchCountdownTimer?.cancel();
          channelId.value = data['channelId'] ?? '';
          token.value = data['token'] ?? '';
          remainingSeconds.value = data['durationSeconds'] ?? 180;

          if (data['icebreakers'] != null) {
            final list = data['icebreakers'] as List;
            icebreakers.assignAll(list.map((i) => i.toString()).toList());
          }

          if (data['partner'] != null) {
            partner.value = SpeedPartnerInfo.fromJson(data['partner']);
          }

          state.value = SpeedDateState.matched;
          SoundService.instance.playBroadcastLiveSound();
          await _joinAgoraChannel();
          _startCountdown();
          _startSessionPoll();
        }
      }
    } catch (e) {
      log('Error polling speed date queue: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// Cancel Queue
  Future<void> cancelQueue() async {
    _queuePollTimer?.cancel();
    _searchCountdownTimer?.cancel();
    state.value = SpeedDateState.idle;
    try {
      await _api.dio.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving queue: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// Join Agora RTC Channel for anonymous audio call
  Future<void> _joinAgoraChannel() async {
    try {
      final micStatus = await Permission.microphone.request();
      if (micStatus != PermissionStatus.granted) {
        log('Microphone permission not granted for speed date', name: 'SpeedDateRouletteController');
        showError('Microphone permission is required to talk on the 3-minute blind date.');
        return;
      }

      _agoraEngine = createAgoraRtcEngine();
      await _agoraEngine!.initialize(
        const RtcEngineContext(appId: CraveConstants.agoraAppId),
      );

      _agoraEngine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            log('Agora Speed Date Joined channel: ${connection.channelId}', name: 'SpeedDateRouletteController');
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) async {
            log('Partner joined speed date audio: $remoteUid', name: 'SpeedDateRouletteController');
            try {
              await _agoraEngine?.muteRemoteAudioStream(uid: remoteUid, mute: false);
              await _agoraEngine?.adjustUserPlaybackSignalVolume(uid: remoteUid, volume: 100);
            } catch (e) {
              log('Error unmuting remote stream: $e', name: 'SpeedDateRouletteController');
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            log('Partner left speed date audio: $remoteUid', name: 'SpeedDateRouletteController');
          },
          onError: (ErrorCodeType err, String msg) {
            log('Agora Speed Date Error: $err - $msg', name: 'SpeedDateRouletteController');
          },
          onLeaveChannel: (RtcConnection connection, RtcStats stats) {
            log('Left speed date channel', name: 'SpeedDateRouletteController');
          },
          onAudioVolumeIndication: (RtcConnection connection, List<AudioVolumeInfo> speakers, int totalVolume, int speakerNumber) {
            bool foundPartner = false;
            bool foundLocal = false;
            for (final speaker in speakers) {
              final vol = ((speaker.volume ?? 0).clamp(0, 255) / 255.0);
              if (speaker.uid == 0) {
                localVolumeLevel.value = vol;
                foundLocal = true;
              } else {
                partnerVolumeLevel.value = vol;
                foundPartner = true;
              }
            }
            if (!foundLocal) localVolumeLevel.value = 0.0;
            if (!foundPartner && totalVolume > 0 && localVolumeLevel.value == 0.0) {
              partnerVolumeLevel.value = (totalVolume.clamp(0, 255) / 255.0);
            } else if (!foundPartner) {
              partnerVolumeLevel.value = 0.0;
            }
          },
        ),
      );

      await _agoraEngine!.enableAudio();
      await _agoraEngine!.enableAudioVolumeIndication(
        interval: 200,
        smooth: 3,
        reportVad: true,
      );
      await _agoraEngine!.setAudioProfile(
        profile: AudioProfileType.audioProfileSpeechStandard,
        scenario: AudioScenarioType.audioScenarioDefault,
      );

      await _agoraEngine!.setDefaultAudioRouteToSpeakerphone(true);
      await _agoraEngine!.setEnableSpeakerphone(isSpeakerphone.value);
      await _agoraEngine!.adjustPlaybackSignalVolume(100);
      await _agoraEngine!.adjustRecordingSignalVolume(100);

      await _agoraEngine!.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );

      await _agoraEngine!.muteLocalAudioStream(false);

      await _agoraEngine!.joinChannel(
        token: token.value,
        channelId: channelId.value,
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
        ),
      );
    } catch (e) {
      log('Error joining Agora voice channel: $e', name: 'SpeedDateRouletteController');
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        _countdownTimer?.cancel();
        // 3 minutes completed -> prompt decision
      }
    });
  }

  void _startSessionPoll() {
    _sessionPollTimer?.cancel();
    _sessionPollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (channelId.value.isEmpty || state.value == SpeedDateState.idle) return;
      try {
        final response = await _api.dio.get(CraveEndpoints.speedDateSession(channelId.value));
        final responseBody = response.data;
        if (responseBody != null && responseBody['data'] != null) {
          final data = responseBody['data'];
          if (data['bothRevealed'] == true) {
            _sessionPollTimer?.cancel();
            bothRevealed.value = true;
            if (data['partner'] != null) {
              partner.value = SpeedPartnerInfo.fromJson(data['partner']);
            }
            state.value = SpeedDateState.mutualReveal;
          }
        }
      } catch (e) {
        log('Error polling speed session: $e', name: 'SpeedDateRouletteController');
      }
    });
  }

  void nextIcebreaker() {
    if (icebreakers.isEmpty) return;
    currentIcebreakerIndex.value = (currentIcebreakerIndex.value + 1) % icebreakers.length;
  }

  Future<void> toggleMute() async {
    try {
      final newMute = !isMuted.value;
      isMuted.value = newMute;
      if (_agoraEngine != null) {
        await _agoraEngine!.muteLocalAudioStream(newMute);
      }
    } catch (e) {
      log('Error toggling mute: $e', name: 'SpeedDateRouletteController');
    }
  }

  Future<void> toggleSpeaker() async {
    try {
      final newSpeaker = !isSpeakerphone.value;
      isSpeakerphone.value = newSpeaker;
      if (_agoraEngine != null) {
        await _agoraEngine!.setEnableSpeakerphone(newSpeaker);
      }
    } catch (e) {
      log('Error toggling speaker: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// Submit "Do you crave more?" decision (Yes / No)
  Future<void> submitDecision(bool craveMore) async {
    hasSubmittedDecision.value = true;
    myDecision.value = craveMore;

    if (!craveMore) {
      // User passed
      endCall();
      return;
    }

    try {
      showLoading();
      final response = await _api.dio.post(
        CraveEndpoints.speedDateReveal,
        data: {
          'channelId': channelId.value,
          'decision': craveMore,
        },
      );
      hideLoading();

      final responseBody = response.data;
      if (responseBody != null && responseBody['data'] != null) {
        final data = responseBody['data'];
        if (data['bothRevealed'] == true) {
          bothRevealed.value = true;
          if (data['partner'] != null) {
            partner.value = SpeedPartnerInfo.fromJson(data['partner']);
          }
          state.value = SpeedDateState.mutualReveal;
        } else {
          showSuccess('🔥 Choice saved! Waiting for your partner to decide...');
        }
      }
    } catch (e) {
      hideLoading();
      showError('Error submitting decision: $e');
    }
  }

  Future<void> _leaveAgora() async {
    try {
      if (_agoraEngine != null) {
        await _agoraEngine!.leaveChannel();
        await _agoraEngine!.release();
        _agoraEngine = null;
      }
    } catch (e) {
      log('Error leaving Agora: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// End Call
  Future<void> endCall() async {
    _countdownTimer?.cancel();
    _sessionPollTimer?.cancel();
    await _leaveAgora();

    try {
      await _api.dio.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving session: $e', name: 'SpeedDateRouletteController');
    }

    state.value = SpeedDateState.idle;
  }

  /// Start direct conversation with newly unlocked mutual match
  Future<void> startDirectChat() async {
    if (partner.value == null) return;

    String targetAgoraUsername = partner.value!.agoraUsername;
    if (targetAgoraUsername.isEmpty) {
      try {
        if (Get.isRegistered<MatchesService>()) {
          final matchesService = Get.find<MatchesService>();
          final profileRes = await matchesService.getUserProfile(partner.value!.id);
          if (profileRes.isSuccess && profileRes.data != null) {
            targetAgoraUsername = profileRes.data['agoraUsername']?.toString() ?? '';
          }
        }
      } catch (e) {
        log('Error fetching partner agora profile: $e', name: 'SpeedDateRouletteController');
      }
    }

    final targetUser = PotentialMatch(
      id: partner.value!.id,
      matchUserId: partner.value!.id,
      interestOverlap: 0,
      matchScore: 100.0,
      questionCompatibility: 100,
      distance: 0,
      profile: Profile(
        id: partner.value!.id,
        firstName: partner.value!.firstName,
        bio: partner.value!.bio,
        age: partner.value!.age,
        address: partner.value!.address,
        pictures: partner.value!.avatar.isNotEmpty
            ? [Picture(url: partner.value!.avatar, current: true, order: 0)]
            : [],
        agoraUsername: targetAgoraUsername,
        isVerified: true,
      ),
    );

    NavigationService().push(
      page: ConversationScreen.path,
      arguments: {'userData': targetUser},
    );
  }
}
