import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_conversation_controller.dart';
//import 'package:flutter_sound/flutter_sound.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/crave_chat_app_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_bubble.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:image_picker/image_picker.dart';

class GroupConversationScreen extends StatelessWidget {
  static const String path = "/groupconversationscreen";
  final  String channel= Get.arguments['channel'];
  final  String roomName= Get.arguments['roomName'];
  final  String groupId= Get.arguments['groupId'];

  


  GroupConversationScreen({super.key});

  @override
  Widget build(BuildContext context) {
 final controllerTag = 'group_controller_${groupId}';


  try {
      Get.delete<GroupConversationController>(tag: controllerTag);
    } catch (e) {
      
      // Controller doesn't exist, which is fine
    }
    final GroupConversationController ctrl = Get.put(
        GroupConversationController(
        channelId: channel.replaceAll(" ", "_"),
        groupId: groupId.replaceAll(" ", "_"),
    ),
    
   tag: controllerTag, 
    ); 

 Get.until((route) {
      if (route.settings.name != path) {
        Get.delete<GroupConversationController>(tag: controllerTag);
      }
      return true;
    });
    
        

    return Scaffold(
     appBar:
     CraveRoundedAppBar(
       roomName,
       subText: "",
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
    }, child: Container(),),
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
