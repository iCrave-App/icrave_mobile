import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
//import 'package:flutter_sound/flutter_sound.dart';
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
 //   final ConversationController ctrl = Get.put(ConversationController("DEMO_CHANNEL_ID"));

    // return Scaffold(
    //   appBar: CraveChatAppBar(
    //     asset: '${CraveConstants.baseImg}/sampleImg.png',
    //     name: 'Debby Roy',
    //     isOnline: true,
    //   ),
    //   body: Column(
    //     children: [
    //       Expanded(
    //         child: Obx(() {
    //           return ListView.builder(
    //             reverse: true,
    //             itemCount: ctrl.messages.length,
    //             itemBuilder: (context, index) {
    //               return MessageBubble(message: ctrl.messages[index]);
    //             },
    //           );
    //         }),
    //       ),
    //       MessageInputBar(
    //         textController: ctrl.chatController,
    //         onEmojiTap: () => ctrl.showEmojiPicker(ctrl.chatController),
    //         onSend: (text) => ctrl.sendMessage(content: text),
    //         onAttach: ctrl.pickFile,
    //         onMicTap: ctrl.toggleRecording,
    //         onTextChanged: ctrl.onTextInputChanged,
    //       ),
    //     ],
    //   ),
    // );

    // Sample users
    const String user1 = "user_123";
    const String user2 = "user_456";
    const String channelId = "direct_chat_${user1}_${user2}";

// Sample conversation
    List<Message> conversation =
   <Message> [
    Message(
        id: "msg_1",
        senderId: user1,
        receiverId: user2,
        channelId: channelId,
        type: MessageType.TXT,
        direction: MessageDirection.SEND,
        text: "Hey, did you get the design files? 📁",
        status: MessageStatus.SUCCESS,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10))),

        Message(
            id: "msg_2",
            senderId: user2,
            receiverId: user1,
            channelId: channelId,
            type: MessageType.TXT,
            direction: MessageDirection.RECEIVE,
            text: "Not yet, can you resend them?",
            status: MessageStatus.SUCCESS,
            timestamp: DateTime.now().subtract(const Duration(minutes: 9))),

        Message(
            id: "msg_3",
            senderId: user1,
            receiverId: user2,
            channelId: channelId,
            type: MessageType.FILE,
            direction: MessageDirection.SEND,
            file: File("/documents/design_specs.pdf"),
            displayName: "Design_Specs.pdf",
            fileSize: 2548000,
            status: MessageStatus.SUCCESS,
            timestamp: DateTime.now().subtract(const Duration(minutes: 8))),

        Message(
            id: "msg_4",
            senderId: user2,
            receiverId: user1,
            channelId: channelId,
            type: MessageType.TXT,
            direction: MessageDirection.RECEIVE,
            text: "Got it! Thanks! 👍",
            status: MessageStatus.SUCCESS,
            timestamp: DateTime.now().subtract(const Duration(minutes: 7))),
/*
        Message(
            id: "msg_5",
            senderId: user1,
            receiverId: user2,
            channelId: channelId,
            type: MessageType.IMAGE,
            direction: MessageDirection.SEND,
            image: File("/images/mockup.png"),
            width: 1200,
            height: 800,
            thumbnailPath: "/thumbnails/mockup_thumb.jpg",
            status: MessageStatus.SUCCESS,
            timestamp: DateTime.now().subtract(const Duration(minutes: 6))),

 */

    Message(
    id: "msg_6",
    senderId: user2,
    receiverId: user1,
    channelId: channelId,
    type: MessageType.VOICE,
    direction: MessageDirection.RECEIVE,
    audioPath: "/audio/response.mp3",
    duration: 30,
    status: MessageStatus.SUCCESS,
    timestamp: DateTime.now().subtract(const Duration(minutes: 5))),

    Message(
    id: "msg_7",
    senderId: user1,
    receiverId: user2,
    channelId: channelId,
    type: MessageType.LOCATION,
    direction: MessageDirection.SEND,
    text: "Meet me here!",
    width: 37.7749,  // Latitude
    height: -122.4194, // Longitude
    status: MessageStatus.SUCCESS,
    timestamp: DateTime.now().subtract(const Duration(minutes: 4))),

    Message(
    id: "msg_8",
    senderId: user2,
    receiverId: user1,
    channelId: channelId,
    type: MessageType.TXT,
    direction: MessageDirection.RECEIVE,
    text: "calendar_invite time 2024-03-15T15:00",
    status: MessageStatus.SUCCESS,
    timestamp: DateTime.now().subtract(const Duration(minutes: 3))),

    Message(
    id: "msg_9",
    senderId: user1,
    receiverId: user2,
    channelId: channelId,
    type: MessageType.TXT,
    direction: MessageDirection.SEND,
    text: "See you then! 🎉",
    status: MessageStatus.PROGRESS,
    timestamp: DateTime.now().subtract(const Duration(minutes: 2))),

    Message(
    id: "msg_10",
    senderId: user2,
    receiverId: user1,
    channelId: channelId,
    type: MessageType.TXT,
    direction: MessageDirection.RECEIVE,
    text: "Looking forward to it! 😊",
    status: MessageStatus.SUCCESS,
    timestamp: DateTime.now().subtract(const Duration(minutes: 1))),


    ];

    return Scaffold(
      appBar: CraveChatAppBar(
        asset: '${CraveConstants.baseImg}/sampleImg.png',
        name: 'Debby Roy',
        isOnline: true,
      ),
      body: Column(
        children: [
          Expanded(
            child:
          //  Obx(() {return
              ListView.builder(
                reverse: true,
                itemCount: conversation.length,
                itemBuilder: (context, index) {
                  return MessageBubble(message: conversation[index]);
                },
              )
            //;}),
          ),
          MessageInputBar(
            textController: TextEditingController(),
           onEmojiTap: (){} ,
           onSend: (text) {

           },
            onAttach: (){},
            onMicTap: (){},
            onTextChanged: (text){

            },
          ),
        ],
      ),
    );
  }
}


