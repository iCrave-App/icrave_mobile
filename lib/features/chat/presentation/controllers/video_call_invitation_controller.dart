import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/models/video_call_invite.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_incoming_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class VideoCallInvitationController extends GetxController {
  final Rxn<VideoCallInvite> _currentInvite = Rxn<VideoCallInvite>();
  VideoCallInvite? get currentInvite => _currentInvite.value;

  void handleIncomingInvite(VideoCallInvite invite) {
    _dismissRouteIfPossible();
    _currentInvite.value = invite;
    NavigationService().push(
      page: VideoIncomingScreen.path,
      arguments: {'invite': invite},
    );
  }

  Future<void> acceptInvite() async {
    final invite = currentInvite;
    if (invite == null) return;

    await _sendCommand(
      targetId: invite.callerAgoraUsername,
      action: 'video_call_accept',
      attributes: {'callId': invite.callId},
    );

    final potentialMatch = _buildPotentialMatchFromInvite(invite);
    _dismissRouteIfPossible();
    _currentInvite.value = null;

    NavigationService().push(
      page: VideoOngoingScreen.path,
      arguments: {
        'userData': potentialMatch,
        'isInitiator': false,
        'callId': invite.callId,
        'channelName': invite.channelName,
        'token': invite.token,
      },
    );
  }

  Future<void> declineInvite() async {
    final invite = currentInvite;
    if (invite == null) return;

    await _sendCommand(
      targetId: invite.callerAgoraUsername,
      action: 'video_call_decline',
      attributes: {'callId': invite.callId},
    );

    _dismissRouteIfPossible();
    _currentInvite.value = null;
  }

  Future<void> cancelInvite(String targetAgoraUsername, String callId) async {
    await _sendCommand(
      targetId: targetAgoraUsername,
      action: 'video_call_cancel',
      attributes: {'callId': callId},
    );
  }

  void dismissInvite() {
    _dismissRouteIfPossible();
    _currentInvite.value = null;
  }

  Future<void> _sendCommand({
    required String targetId,
    required String action,
    Map<String, dynamic>? attributes,
  }) async {
    final message = ChatMessage.createCmdSendMessage(
      targetId: targetId,
      action: action,
      deliverOnlineOnly: false,
    );
    if (attributes != null) {
      message.attributes = attributes;
    }
    await AgoraChatService.client.chatManager.sendMessage(message);
  }

  PotentialMatch _buildPotentialMatchFromInvite(VideoCallInvite invite) {
    final chatController =
        Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
    PotentialMatch? match = chatController?.findMatchByAgoraUsername(
      invite.callerAgoraUsername,
    );

    if (match != null) {
      return match;
    }

    return PotentialMatch(
      id: invite.matchId.isEmpty ? invite.callId : invite.matchId,
      matchUserId: invite.callerUserId,
      interestOverlap: 0,
      matchScore: 0,
      questionCompatibility: 0,
      distance: 0,
      profile: Profile(
        id: invite.callerUserId,
        firstName: invite.callerName,
        address: '',
        pictures: _buildPictures(invite.callerAvatarUrl),
        agoraUsername: invite.callerAgoraUsername,
        age: invite.callerAge ?? 0,
      ),
    );
  }

  void _dismissRouteIfPossible() {
    final navigator = NavigationService().navigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator!.pop();
    }
  }

  List<Picture> _buildPictures(String? rawUrl) {
    final sanitized = _sanitizeImageUrl(rawUrl);
    if (sanitized == null) {
      return [];
    }
    return [
      Picture(
        url: sanitized,
        current: true,
        order: 0,
      ),
    ];
  }

  String? _sanitizeImageUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }
}
