import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/models/voice_call_invite.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_incoming_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart' as pm;
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:agora_chat_sdk/agora_chat_sdk.dart';

class VoiceCallInvitationController extends GetxController {
  final Rxn<VoiceCallInvite> _currentInvite = Rxn<VoiceCallInvite>();
  VoiceCallInvite? get currentInvite => _currentInvite.value;

  void handleIncomingInvite(VoiceCallInvite invite) {
    _dismissRouteIfPossible();
    _currentInvite.value = invite;
    NavigationService().push(page: VoiceIncomingScreen.path, arguments: {
      'invite': invite,
    });
  }

  Future<void> acceptInvite() async {
    final invite = currentInvite;
    if (invite == null) return;

    await _sendCommand(
      targetId: invite.callerAgoraUsername,
      action: 'voice_call_accept',
      attributes: {
        'callId': invite.callId,
      },
    );

    final potentialMatch = _buildPotentialMatchFromInvite(invite);
    _dismissRouteIfPossible();
    _currentInvite.value = null;

    NavigationService().push(
      page: VoiceOngoingScreen.path,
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
      action: 'voice_call_decline',
      attributes: {
        'callId': invite.callId,
      },
    );

    _dismissRouteIfPossible();
    _currentInvite.value = null;
  }

  Future<void> cancelInvite(String targetAgoraUsername, String callId) async {
    await _sendCommand(
      targetId: targetAgoraUsername,
      action: 'voice_call_cancel',
      attributes: {
        'callId': callId,
      },
    );
  }

  void dismissInvite() {
    _dismissRouteIfPossible();
    _currentInvite.value = null;
  }

  void _dismissRouteIfPossible() {
    final navigator = NavigationService().navigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator!.pop();
    }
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

  pm.PotentialMatch _buildPotentialMatchFromInvite(VoiceCallInvite invite) {
    final chatController =
        Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
   pm. PotentialMatch? match = chatController?.findMatchByAgoraUsername(
      invite.callerAgoraUsername,
    );

    if (match != null) {
      return match;
    }

    return pm.PotentialMatch(
      id: invite.matchId.isEmpty ? invite.callId : invite.matchId,
      matchUserId: invite.callerUserId,
      interestOverlap: 0,
      matchScore: 0,
      questionCompatibility: 0,
      distance: 0,
      profile: pm.Profile(
        id: invite.callerUserId,
        firstName: invite.callerName,
        address: '',
        pictures: _buildPictures(invite.callerAvatarUrl),
        agoraUsername: invite.callerAgoraUsername,
        age: invite.callerAge ?? 0,
      ),
    );
  }

  List<pm.Picture> _buildPictures(String? rawUrl) {
    final sanitized = _sanitizeImageUrl(rawUrl);
    if (sanitized == null) {
      return [];
    }
    return [
      pm.Picture(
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
