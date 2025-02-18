import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
/*
class MessageBubble extends StatelessWidget {
  final Message message;
  final AudioPlayer _audioPlayer = AudioPlayer();

  MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {

    final currentUserId = AgoraChatService.client.currentUserId!;

    final isSentbyMe = message.senderId == currentUserId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Align(
        alignment: isSentbyMe
            ? Alignment.centerRight
            : Alignment.centerLeft, // Adjust for sender/receiver later
        child: Container(
          width: 150.w,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSentbyMe ? CraveColors.dark_red : Colors.grey[400],
            borderRadius: isSentbyMe
                ? const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                    bottomLeft: Radius.circular(6))
                : const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                    bottomRight: Radius.circular(6)),
          ),
          child: message.type == MessageType.TXT
              ? Text(
                  message.text ?? "",
                  style: CraveTextStyles.caption1(context).copyWith(
                      color: isSentbyMe ? CraveColors.white : Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w500),
                  softWrap: true,
                )
              : message.type == MessageType.IMAGE
                  ? Image.file(message.image!, width: 150, height: 150)
                  : message.type == MessageType.FILE
                      ? Row(children: [
                          PhosphorIcon(
                              PhosphorIcons.file(PhosphorIconsStyle.light)),
                          Text(
                            "File Attached",
                            style: CraveTextStyles.caption1(context).copyWith(
                                color: isSentbyMe
                                    ? CraveColors.white
                                    : Colors.black87,
                                fontSize: 10,
                                fontWeight: FontWeight.w500),
                          )
                        ])
                      : IconButton(
                          icon: PhosphorIcon(
                            PhosphorIcons.file(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red,
                          ),
                          onPressed: () => _audioPlayer
                              .play(DeviceFileSource(message.audioPath!)),
                        ),
        ),
      ),
    );
  }
}

 */

class MessageBubble extends StatelessWidget{

  final Message message;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final isSent;

  MessageBubble({required this.message}){
   isSent=  message.direction == MessageDirection.SEND;
  }

  @override
  Widget build(BuildContext context) {
   return buildMessageBubble(context, message);
  }

  Widget buildMessageBubble(BuildContext context, Message message) {
    final currentUserId = 'current_user_id'; // Get from your auth system


    return Row(
      mainAxisAlignment: isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Flexible( // Add Flexible to prevent overflow
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
              minWidth: MediaQuery.of(context).size.width * 0.30, // Add minimum width for empty states
            ),
            decoration: BoxDecoration(
              color: isSent ? CraveColors.dark_red : Colors.grey[200],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
                bottomLeft: isSent ? Radius.circular(12.r) : Radius.zero,
                bottomRight: isSent ? Radius.zero : Radius.circular(12.r),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            margin: EdgeInsets.symmetric(vertical: 5.h, horizontal: 8.w),
            child: IntrinsicWidth( // Use IntrinsicWidth for proper column sizing
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.chatType == ChatType.GroupChat && !isSent)
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        message.senderId,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),

                  Flexible( // Allow content to expand
                    child: _buildMessageContent(context, message),
                  ),

                  Align( // Right-align status indicators
                    alignment: Alignment.centerRight,
                    child: _buildMessageStatus(message),
                  ),



                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageContent(context,Message message) {
    switch (message.type) {
      case MessageType.IMAGE:
        return Image.file(File(message.image!.path));
      case MessageType.FILE:
        return FilePreviewidget(context,file: message.file! );
      case MessageType.VOICE:
        return AudioPlayerWidget(audioPath: message.audioPath!);
      default:
        return Text(
          message.text ?? '',
          softWrap: true, // Allows text wrapping
          overflow: TextOverflow.visible,
          style: TextStyle(
            color: message.direction == MessageDirection.SEND
                ? Colors.white
                : Colors.black,
          ),
        );
    }
  }

  Widget _buildMessageStatus(Message message) {
    return Row(

      mainAxisAlignment: MainAxisAlignment.end,

      children: [
        Text(
          DateFormat('HH:mm').format(message.timestamp),
          style: TextStyle(
            fontSize: 10,
            color: message.direction == MessageDirection.SEND
                ? Colors.white54
                : Colors.grey,
          ),
        ),
        if (message.direction == MessageDirection.SEND) ...[
          Icon(
            message.hasRead ? Icons.done_all : Icons.done,
            size: 12,
            color: message.hasRead ? Colors.blue : Colors.white54,
          ),
          SizedBox(width: 4.w),
        ],
      ],
    );
  }

  Widget FilePreviewidget(context,{ required File file}) {

    return Row(children: [
      PhosphorIcon(
          PhosphorIcons.file(PhosphorIconsStyle.light)),
      Text(
        "File Attached",
        style: CraveTextStyles.caption1(context).copyWith(
            color: isSent
                ? CraveColors.white
                : Colors.black87,
            fontSize: 10,
            fontWeight: FontWeight.w500),
      )
    ]);
  }

  Widget AudioPlayerWidget({required String audioPath}) {

    return IconButton(
      icon: PhosphorIcon(
        PhosphorIcons.file(PhosphorIconsStyle.light),
        color: CraveColors.dark_red,
      ),
      onPressed: () => _audioPlayer
          .play(DeviceFileSource(message.audioPath!)),
    );
  }

}

// In your message bubble widget
