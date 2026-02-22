import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_conversation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_members_controller.dart';
//import 'package:flutter_sound/flutter_sound.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/group_chat_app_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/enhanced_message_bubble.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/enhanced_typing_indicator.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';

class GroupConversationScreen extends StatelessWidget {
  static const String path = "/groupconversationscreen";
  final String channel = Get.arguments['channel'];
  final String roomName = Get.arguments['roomName'];
  final String groupId = Get.arguments['groupId'];
  final String roomAvatar = Get.arguments['roomAvatar'] ?? '';
  final int memberCount = Get.arguments['memberCount'] ?? 0;
  final bool isAdmin = Get.arguments['isAdmin'] ?? false;

  GroupConversationScreen({super.key});

  final RoomsController controller = Get.find<RoomsController>();

  String _getSenderName(String senderId) {
    // Mock data for group members - replace with actual member data
    print("getttinggg User name for id: $senderId");

    final member = controller.findMember(senderId);
    if (member == null) {
      //  showError("Member not found");

      return "Unknown";
    }
// safe to use member
    print(member.firstName);

    return member.firstName ?? senderId;
  }

  String? _getSenderAvatar(String senderId) {
    // Mock data for member avatars - replace with actual avatar URLs
    final memberAvatars = {
      'user1': 'https://i.pravatar.cc/150?img=1',
      'user2': 'https://i.pravatar.cc/150?img=2',
      'user3': 'https://i.pravatar.cc/150?img=3',
      'admin': 'https://i.pravatar.cc/150?img=4',
    };
    return memberAvatars[senderId];
  }

  @override
  Widget build(BuildContext context) {
    final controllerTag = 'group_controller_${groupId}';

    try {
      Get.delete<GroupConversationController>(tag: controllerTag);
    } catch (e) {}
    final GroupConversationController ctrl = Get.put(
      GroupConversationController(
        channelId: channel.replaceAll(" ", "_"),
        groupId: groupId.replaceAll(" ", "_"),
      ),
      tag: controllerTag,
    );
    ctrl.setRoomMembers(controller.roomMembers);

    // Keep controller alive to preserve messages
    // Get.until((route) {
    //   if (route.settings.name != path) {
    //     Get.delete<GroupConversationController>(tag: controllerTag);
    //   }
    //   return true;
    // });

    return Scaffold(
      appBar: GroupChatAppBar(
        roomName: roomName,
        roomAvatar: roomAvatar,
        memberCount: memberCount,
        //channell holds the room id value
        roomId: channel,
        groupId: groupId,
        isAdmin: isAdmin,
      ),
      body: Column(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              if (scrollNotification is ScrollUpdateNotification &&
                  scrollNotification.metrics.pixels <= 100) {
                ctrl.loadMoreMessages();
              }
              return false;
            },
            child: Container(),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Obx(() {
                    return ListView.builder(
                      reverse: true,
                      itemCount: ctrl.messages.length,
                      itemBuilder: (context, index) {
                        final message = ctrl.messages[index];
                        return EnhancedMessageBubble(
                          message: message,
                          isGroupChat: true,
                          senderName: _getSenderName(message.senderId),
                          senderAvatar: _getSenderAvatar(message.senderId),
                          groupStatus: ctrl.messageStatuses[message.id],
                          isOnline: ctrl.isUserOnline(message.senderId),
                        );
                      },
                    );
                  }),
                ),
                Obx(() => EnhancedTypingIndicator(
                      typingText: ctrl.typingStatus.value,
                    )),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                if (!ctrl.showMentions.value) {
                  return const SizedBox.shrink();
                }
                final suggestions = ctrl.mentionSuggestions;
                return Material(
                  color: Colors.white,
                  elevation: 8,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 180),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: suggestions.length,
                      separatorBuilder: (_, __) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Divider(
                            height: 2,
                            color: Colors.grey.shade100.withOpacity(0.8)),
                      ),
                      itemBuilder: (context, index) {
                        final member = suggestions[index];
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: member.pictures.isNotEmpty
                                  ? NetworkImage(member.pictures.first.url)
                                  : null,
                              child: member.pictures.isNotEmpty
                                  ? null
                                  : const Icon(Icons.person),
                            ),
                            title: Text(member.firstName),
                            // subtitle: Text(member.agoraUsername),
                            onTap: () {
                              ctrl.insertMention(member);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
              MessageInputBar(
                textController: ctrl.chatController,
                onEmojiTap: () => ctrl.showEmojiPicker(ctrl.chatController),
                onSend: (text) {
                  ctrl.sendMessage(content: text);
                  ctrl.updateMentionSuggestions('');
                },
                onAttach: ctrl.pickFile,
                onMicTap: ctrl.toggleRecording,
                onTextChanged: (text) {
                  ctrl.onTextInputChanged(text);
                  ctrl.updateMentionSuggestions(text);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
