import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/video_message_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/file_utils.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final isSent;

  MessageBubble({required this.message}) {
    isSent = message.direction == MessageDirection.SEND;
  }

  @override
  Widget build(BuildContext context) {
    return buildMessageBubble(context, message);
  }

  Widget buildMessageBubble(BuildContext context, Message message) {
    return Row(
      mainAxisAlignment:
          isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Flexible(
          // Add Flexible to prevent overflow
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
              minWidth: MediaQuery.of(context).size.width *
                  0.30, // Add minimum width for empty states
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
            child: IntrinsicWidth(
              // Use IntrinsicWidth for proper column sizing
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
                  Flexible(
                    // Allow content to expand
                    child: _buildMessageContent(context, message),
                  ),
                  Align(
                    // Right-align status indicators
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

  Widget _buildMessageContent(context, Message message) {
    switch (message.type) {
      case MessageType.IMAGE:
        final localFile = _localFileFor(message, preferImage: true);
        if (localFile != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.file(localFile),
          );
        }
        final remotePath = _firstNonEmpty(message.body, const [
          'thumbnailRemotePath',
          'remotePath',
          'remoteUrl',
        ]);
        if (remotePath != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.network(remotePath,
                errorBuilder: (_, __, ___) =>
                    const Text('Image not available')),
          );
        }
        return const Text('Image not available');
      case MessageType.FILE:
        final remotePath = _firstNonEmpty(message.body, const [
          'remotePath',
          'remoteUrl',
        ]);
        final displayName = _firstNonEmpty(message.body, const [
              'displayName',
              'fileName',
            ]) ??
            'Attachment';
        final secret = message.body['secret'] as String? ?? '';
        if (remotePath != null) {
          return FileDownloadWidget(
            context: context,
            remoteUrl: remotePath,
            displayName: displayName,
            secretKey: secret,
            isSent: isSent,
          );
        }

        final localFile = _localFileFor(message);
        if (localFile != null) {
          return _buildLocalFilePreview(
            context,
            displayName: displayName,
            isSent: isSent,
          );
        }

        return const Text('File not available');
      case MessageType.VOICE:
        final audioPath = message.audioPath ??
            _firstNonEmpty(message.body, const ['localPath']);
        if (audioPath != null && audioPath.isNotEmpty) {
          return AudioPlayerWidget(audioPath: audioPath);
        }
        return const Text('Audio not available');

      case MessageType.VIDEO: // or MessageType.VIDEO if you add it
        final localFile = _localFileFor(message);
        if (localFile != null) {
          return VideoMessageWidget(
            videoFile: localFile,
            isSent: isSent,
          );
        }
        final remotePath = _firstNonEmpty(message.body, const [
          'remotePath',
          'remoteUrl',
        ]);
        if (remotePath != null) {
          return _buildLocalFilePreview(
            context,
            displayName: _firstNonEmpty(message.body, const [
                  'displayName',
                  'fileName',
                ]) ??
                'Video message',
            isSent: isSent,
          );
        }
        return const Text('Video not available');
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

  Widget FileDownloadWidget({
    required BuildContext context,
    required String remoteUrl,
    required String displayName,
    required String secretKey,
    bool isSent = false,
  }) {
    return Row(
      children: [
        Icon(Icons.insert_drive_file,
            color: isSent ? Colors.white : Colors.black),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            displayName,
            style: CraveTextStyles.caption1(context).copyWith(
              color: isSent ? CraveColors.white : Colors.black87,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.download),
          color: isSent ? Colors.white : Colors.black,
          onPressed: () async {
            // implement download logic here
            final file = await downloadFile(remoteUrl, displayName, secretKey);
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Downloaded to ${file.path}')));
          },
        ),
      ],
    );
  }

  Widget AudioPlayerWidget({required String audioPath}) {
    return IconButton(
      icon: PhosphorIcon(
        PhosphorIcons.file(PhosphorIconsStyle.light),
        color: CraveColors.dark_red,
      ),
      onPressed: () => _audioPlayer.play(DeviceFileSource(audioPath)),
    );
  }
}

// In your message bubble widget

File? _localFileFor(Message message, {bool preferImage = false}) {
  final potentialPaths = <String?>[
    if (preferImage && message.image != null) message.image!.path,
    message.body['localPath'] as String?,
    if (message.file != null) message.file!.path,
    if (!preferImage && message.image != null) message.image!.path,
  ];

  for (final path in potentialPaths) {
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return file;
      }
    }
  }
  return null;
}

String? _firstNonEmpty(Map<String, dynamic> body, List<String> keys) {
  for (final key in keys) {
    final value = body[key];
    if (value is String && value.isNotEmpty) {
      return value;
    }
  }
  return null;
}

Widget _buildLocalFilePreview(BuildContext context,
    {required String displayName, bool isSent = false}) {
  return Row(
    children: [
      Icon(Icons.insert_drive_file,
          color: isSent ? Colors.white : Colors.black87),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          displayName,
          style: CraveTextStyles.caption1(context).copyWith(
            color: isSent ? CraveColors.white : Colors.black87,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
