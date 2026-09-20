import 'dart:async';
import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

enum SpeedDateState { idle, queueing, matched, callEnded, mutualReveal, timeout }

class SpeedPartnerInfo {
  final String id;
  final String firstName;
  final String avatar;
  final String bio;
  final int age;
  final String address;

  SpeedPartnerInfo({
    required this.id,
    required this.firstName,
    required this.avatar,
    required this.bio,
    required this.age,
    required this.address,
  });

  factory SpeedPartnerInfo.fromJson(Map<String, dynamic> json) {
    return SpeedPartnerInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['firstName'] ?? 'Anonymous Craver',
      avatar: json['avatar'] ?? '',
      bio: json['bio'] ?? '',
      age: json['age'] ?? 25,
      address: json['address'] ?? '',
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

  RtcEngine? _agoraEngine;
  Timer? _countdownTimer;
  Timer? _searchCountdownTimer;
  Timer? _queuePollTimer;
  Timer? _sessionPollTimer;

  @override
  void onClose() {
    _cleanup();
    super.onClose();
  }

  void _cleanup() {
    _countdownTimer?.cancel();
    _searchCountdownTimer?.cancel();
    _queuePollTimer?.cancel();
    _sessionPollTimer?.cancel();
    _leaveAgora();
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
      await _api.dio!.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving queue on timeout: $e', name: 'SpeedDateRouletteController');
    }
  }

  Future<void> _pollQueue() async {
    try {
      final response = await _api.dio!.post(CraveEndpoints.speedDateQueue);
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
      await _api.dio!.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving queue: $e', name: 'SpeedDateRouletteController');
    }
  }

  /// Join Agora RTC Channel for anonymous audio call
  Future<void> _joinAgoraChannel() async {
    try {
      _agoraEngine = createAgoraRtcEngine();
      await _agoraEngine!.initialize(
        const RtcEngineContext(appId: CraveConstants.agoraAppId),
      );

      await _agoraEngine!.enableAudio();
      await _agoraEngine!.setAudioProfile(
        profile: AudioProfileType.audioProfileDefault,
        scenario: AudioScenarioType.audioScenarioMeeting,
      );

      await _agoraEngine!.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );

      await _agoraEngine!.joinChannel(
        token: token.value,
        channelId: channelId.value,
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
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
        final response = await _api.dio!.get(CraveEndpoints.speedDateSession(channelId.value));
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
      final response = await _api.dio!.post(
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
      await _api.dio!.post(CraveEndpoints.speedDateLeave);
    } catch (e) {
      log('Error leaving session: $e', name: 'SpeedDateRouletteController');
    }

    state.value = SpeedDateState.idle;
  }

  /// Start direct conversation with newly unlocked mutual match
  void startDirectChat() {
    if (partner.value == null) return;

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
        agoraUsername: '',
        isVerified: true,
      ),
    );

    NavigationService().push(
      page: ConversationScreen.path,
      arguments: {'userData': targetUser},
    );
  }
}
