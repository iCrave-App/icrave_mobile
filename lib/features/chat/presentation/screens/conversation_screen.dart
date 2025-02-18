import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
//import 'package:flutter_sound/flutter_sound.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/crave_chat_app_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_bubble.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:image_picker/image_picker.dart';


class ConversationScreen extends StatelessWidget {
  static const String path = "/conversationscreen";

  const ConversationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ConversationController ctrl = Get.put(ConversationController("DEMO_CHANNEL_ID"));

    return Scaffold(
      appBar: CraveChatAppBar(
        asset: '${CraveConstants.baseImg}/sampleImg.png',
        name: 'Debby Roy',
        isOnline: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              return ListView.builder(
                reverse: true,
                itemCount: ctrl.messages.length,
                itemBuilder: (context, index) {
                  return MessageBubble(message: ctrl.messages[index]);
                },
              );
            }),
          ),
          MessageInputBar(
            textController: ctrl.chatController,
            onEmojiTap: () => ctrl.showEmojiPicker(ctrl.chatController),
            onSend: (text) => ctrl.sendMessage(content: text),
            onAttach: ctrl.pickFile,
            onMicTap: ctrl.toggleRecording,
            onTextChanged: ctrl.onTextInputChanged,
          ),
        ],
      ),
    );
  }
}


