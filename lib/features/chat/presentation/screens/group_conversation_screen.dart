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
import 'package:icrave_mobile/features/chat/presentation/widgets/group_trivia_widget.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';

class GroupConversationScreen extends StatefulWidget {
  static const String path = "/groupconversationscreen";
  const GroupConversationScreen({super.key});

  @override
  State<GroupConversationScreen> createState() => _GroupConversationScreenState();
}

class _GroupConversationScreenState extends State<GroupConversationScreen> {
  final String channel = Get.arguments['channel'];
  final String roomName = Get.arguments['roomName'];
  final String groupId = Get.arguments['groupId'];
  final String roomAvatar = Get.arguments['roomAvatar'] ?? '';
  final int memberCount = Get.arguments['memberCount'] ?? 0;
  final bool isAdmin = Get.arguments['isAdmin'] ?? false;

  final RoomsController controller = Get.find<RoomsController>();
  bool _showTrivia = false;

  String _getSenderName(String senderId) {
    final member = controller.findMember(senderId);
    if (member == null) {
      return senderId;
    }
    final name = "${member.firstName ?? ''} ${member.lastName ?? ''}".trim();
    return name.isNotEmpty ? name : senderId;
  }

  String? _getSenderAvatar(String senderId) {
    final member = controller.findMember(senderId);
    if (member != null && member.pictures.isNotEmpty) {
      return member.pictures.first.url;
    }
    return null;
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

    final chatRoom = controller.chatRooms.firstWhereOrNull((r) => r.id == channel || r.groupId == groupId);
    final String themeName = chatRoom?.vibeTheme ?? 'Sunset';

    BoxDecoration backgroundDecoration;
    switch (themeName) {
      case 'Midnight':
        backgroundDecoration = const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
        break;
      case 'Neon':
        backgroundDecoration = const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF8A2387), Color(0xFFE94057), Color(0xFFF27121)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
        break;
      case 'Gold':
        backgroundDecoration = const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF111111), Color(0xFF2E2514), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
        break;
      case 'Sunset':
      default:
        backgroundDecoration = const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFDEBEE), Color(0xFFF9E8E8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );
    }

    return Scaffold(
      appBar: GroupChatAppBar(
        roomName: roomName,
        roomAvatar: roomAvatar,
        memberCount: memberCount,
        roomId: channel,
        groupId: groupId,
        isAdmin: isAdmin,
        onTriviaTap: () {
          setState(() {
            _showTrivia = !_showTrivia;
          });
        },
      ),
      body: Container(
        decoration: backgroundDecoration,
        child: Column(
          children: [
            if (_showTrivia)
              GroupTriviaWidget(roomId: channel),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (scrollNotification) {
                        if (scrollNotification is ScrollUpdateNotification &&
                            scrollNotification.metrics.maxScrollExtent > 0 &&
                            scrollNotification.metrics.pixels >=
                                scrollNotification.metrics.maxScrollExtent - 100 &&
                            !ctrl.isLoadingMore.value) {
                          ctrl.loadMoreMessages();
                        }
                        return false;
                      },
                      child: Obx(() {
                        if (ctrl.isLoading.value && ctrl.messages.isEmpty) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return ListView.builder(
                          reverse: true,
                          itemCount: ctrl.messages.length + (ctrl.isLoadingMore.value ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == ctrl.messages.length) {
                              return const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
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
      ),
    );
  }
}
