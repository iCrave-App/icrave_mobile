import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
//import 'package:flutter_sound/flutter_sound.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/crave_chat_app_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_bubble.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/typing_indicator.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:image_picker/image_picker.dart';

class ConversationScreen extends StatefulWidget {
  static const String path = "/conversationscreen";
  final PotentialMatch userData = Get.arguments['userData'];

  ConversationScreen({Key? key}) : super(key: key);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with WidgetsBindingObserver {
  late final PotentialMatch userData = Get.arguments["userData"];
  late ConversationController ctrl;
  bool get _isKeyboardVisible => MediaQuery.of(context).viewInsets.bottom > 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (Get.isRegistered<ConversationController>()) {
      Get.delete<ConversationController>();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<ChatController>()) {
        final chatCtrl = Get.find<ChatController>();
        chatCtrl.registerMatchProfile(userData);
      }
    });
    ctrl = Get.put(
        ConversationController(channelId: userData.profile.agoraUsername));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).viewInsets.bottom > 0) {
        ctrl.hideEmojiPicker();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ConversationController ctrl = Get.find<ConversationController>();

    return Scaffold(
      appBar: CraveChatAppBar(
        isOnline: true,
        userData: userData,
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
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                FocusScope.of(context).unfocus();
                ctrl.hideEmojiPicker();
              },
              child: Obx(() {
                return ListView.builder(
                  reverse: true,
                  itemCount: ctrl.messages.length + (ctrl.isOtherUserTyping.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == 0 && ctrl.isOtherUserTyping.value) {
                      return TypingIndicator(userName: userData.profile.firstName);
                    }
                    final messageIndex = ctrl.isOtherUserTyping.value ? index - 1 : index;
                    return MessageBubble(message: ctrl.messages[messageIndex]);
                  },
                );
              }),
            ),
          ),
          Obx(() {
            if (ctrl.isBlockedByMe.value) {
              return SafeArea(
                top: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  color: Colors.red.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.block, color: Colors.red.shade700, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You have blocked ${userData.profile.firstName}. They can no longer message you.',
                          style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final shouldShowEmojiPicker =
                ctrl.isEmojiVisible.value && !_isKeyboardVisible;
            return SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() {
                    if (!ctrl.isIcebreakersVisible.value) return const SizedBox.shrink();

                    return Container(
                      color: const Color(0xFFF9E8E8),
                      padding: const EdgeInsets.only(top: 8, bottom: 4, left: 10, right: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.auto_awesome, color: Colors.amber, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    "AI Conversation Spark",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[800],
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: ctrl.toggleIcebreakersVisibility,
                                child: Icon(Icons.close, size: 16, color: Colors.red[800]),
                              )
                            ],
                          ),
                          const SizedBox(height: 8),
                          ctrl.isLoadingIcebreakers.value
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation(Colors.red),
                                      ),
                                    ),
                                  ),
                                )
                              : SizedBox(
                                  height: 38.h,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: ctrl.icebreakers.length,
                                    itemBuilder: (context, index) {
                                      final prompt = ctrl.icebreakers[index];
                                      return GestureDetector(
                                        onTap: () {
                                          ctrl.chatController.text = prompt;
                                          ctrl.chatController.selection = TextSelection.fromPosition(
                                            TextPosition(offset: prompt.length),
                                          );
                                          ctrl.onTextInputChanged(prompt);
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.only(right: 8),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(18),
                                            border: Border.all(color: Colors.red[100]!),
                                          ),
                                          child: Center(
                                            child: Text(
                                              prompt,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ],
                      ),
                    );
                  }),
                  Obx(() => MessageInputBar(
                    textController: ctrl.chatController,
                    onEmojiTap: () => ctrl.showEmojiPicker(ctrl.chatController),
                    onSend: (text) => ctrl.sendMessage(content: text),
                    onAttach: ctrl.pickFile,
                    onMicTap: ctrl.toggleRecording,
                    onTextChanged: ctrl.onTextInputChanged,
                    isRecording: ctrl.isRecording.value,
                    recordingDuration: ctrl.recordingDuration.value,
                    onAiSparkTap: () => ctrl.fetchIcebreakers(userData.profile.id),
                  )),
                  if (shouldShowEmojiPicker)
                    SizedBox(
                      height: 250,
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) {
                          final newText =
                              ctrl.chatController.text + emoji.emoji;
                          ctrl.chatController
                            ..text = newText
                            ..selection = TextSelection.fromPosition(
                              TextPosition(offset: newText.length),
                            );
                          ctrl.onTextInputChanged(newText);
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
