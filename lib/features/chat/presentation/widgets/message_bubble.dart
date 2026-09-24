import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/date_invitation_card.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/file_preview_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/online_status_indicator.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/video_message_widget.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/voice_message_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/file_utils.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String? senderAvatar;
  final String? senderName;
  final bool isGroupChat;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final isSent;

  MessageBubble({
    required this.message,
    this.senderAvatar,
    this.senderName,
    this.isGroupChat = false,
  }) {
    isSent = message.direction == MessageDirection.SEND;
  }

  @override
  Widget build(BuildContext context) {
    return buildMessageBubble(context, message);
  }

  Widget buildMessageBubble(BuildContext context, Message message) {
    final replyText = message.body['replyText'] as String? ??
        message.body['quotedText'] as String?;
    final replySender = message.body['replySender'] as String? ??
        message.body['quotedSender'] as String?;

    final isDateInvite = message.body['actionType'] == 'date:invite' ||
        message.body['actionType'] == 'date:invite:accepted' ||
        message.body['actionType'] == 'date:invite:declined';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
      child: Column(
        crossAxisAlignment:
            isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isSent && isGroupChat) ...[
                Padding(
                  padding: EdgeInsets.only(right: 8.w, bottom: 4.h),
                  child: UserAvatarWithStatus(
                    avatarUrl: senderAvatar,
                    isOnline: _isUserOnline(message.senderId),
                    radius: 16,
                    fallbackText: senderName,
                  ),
                ),
              ],
              if (isDateInvite)
                Column(
                  crossAxisAlignment:
                      isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    DateInvitationCard(
                      message: message,
                      isSent: isSent,
                    ),
                    SizedBox(height: 3.h),
                    _buildMessageStatus(message),
                  ],
                )
              else
                IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 100.w,
                      maxWidth: MediaQuery.of(context).size.width * 0.76,
                    ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSent
                          ? CraveColors.dark_red
                          : const Color(0xFFF2F4F7),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                        bottomLeft: isSent ? Radius.circular(16.r) : Radius.circular(4.r),
                        bottomRight: isSent ? Radius.circular(4.r) : Radius.circular(16.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isGroupChat && !isSent)
                          Padding(
                            padding: EdgeInsets.only(bottom: 4.h),
                            child: Text(
                              senderName ?? message.senderId,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                                color: CraveColors.dark_red,
                              ),
                            ),
                          ),
                        // Quoted/Replied message block if available
                        if (replyText != null && replyText.isNotEmpty)
                          Container(
                            margin: EdgeInsets.only(bottom: 6.h),
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: isSent
                                  ? Colors.black.withOpacity(0.15)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border(
                                left: BorderSide(
                                  color: isSent ? Colors.white70 : CraveColors.dark_red,
                                  width: 3.w,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (replySender != null && replySender.isNotEmpty)
                                  Text(
                                    replySender,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: isSent ? Colors.white : CraveColors.dark_red,
                                    ),
                                  ),
                                Text(
                                  replyText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: isSent ? Colors.white70 : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        _buildMessageContent(context, message),
                        SizedBox(height: 4.h),
                        _buildMessageStatus(message),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // "Seen" indicator below sent bubble matching reference screenshot
          if (isSent && message.hasRead)
            Padding(
              padding: EdgeInsets.only(top: 2.h, right: 6.w),
              child: Text(
                'Seen',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(context, Message message) {
    switch (message.type) {
      case MessageType.IMAGE:
        final localFile = _localFileFor(message, preferImage: true);
        if (localFile != null) {
          return GestureDetector(
            onTap: () => _openFilePreview(localFile, 'image/jpeg'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.file(localFile),
            ),
          );
        }
        final remotePath = _firstNonEmpty(message.body, const [
          'thumbnailRemotePath',
          'remotePath',
          'remoteUrl',
        ]);
        if (remotePath != null) {
          return GestureDetector(
            onTap: () => _openNetworkFilePreview(remotePath, 'image/jpeg'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(remotePath,
                  errorBuilder: (_, __, ___) =>
                      const Text('Image not available')),
            ),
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
          return GestureDetector(
            onTap: () => _openFilePreview(localFile, _getFileType(displayName)),
            child: _buildLocalFilePreview(
              context,
              displayName: displayName,
              isSent: isSent,
            ),
          );
        }

        return const Text('File not available');
      case MessageType.VOICE:
        return VoiceMessageWidget(message: message);

      case MessageType.VIDEO:
        final localFile = _localFileFor(message);
        if (localFile != null) {
          return GestureDetector(
            onTap: () => _openFilePreview(localFile, 'video/mp4'),
            child: VideoMessageWidget(
              videoFile: localFile,
              isSent: isSent,
            ),
          );
        }
        final remotePath = _firstNonEmpty(message.body, const [
          'remotePath',
          'remoteUrl',
        ]);
        if (remotePath != null) {
          return GestureDetector(
            onTap: () => _openNetworkFilePreview(remotePath, 'video/mp4'),
            child: _buildLocalFilePreview(
              context,
              displayName: _firstNonEmpty(message.body, const [
                    'displayName',
                    'fileName',
                  ]) ??
                  'Video message',
              isSent: isSent,
            ),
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
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('HH:mm').format(message.timestamp),
            style: TextStyle(
              fontSize: 11.sp,
              color: message.direction == MessageDirection.SEND
                  ? Colors.white70
                  : Colors.grey[600],
            ),
          ),
          if (message.direction == MessageDirection.SEND) ...[
            SizedBox(width: 4.w),
            _buildStatusIcon(message),
          ]
        ],
      ),
    );
  }

  Widget _buildStatusIcon(Message message) {
    if (isGroupChat && message.direction == MessageDirection.SEND) {
      return GestureDetector(
        onTap: () => _showReadReceipts(message),
        child: _getStatusIcon(message),
      );
    }
    return _getStatusIcon(message);
  }

  Widget _getStatusIcon(Message message) {
    if (message.hasRead) {
      return Icon(
        Icons.done_all,
        size: 16,
        color: Colors.green,
      );
    } else if (message.hasDeliverAck) {
      return Icon(
        Icons.done_all,
        size: 16,
        color: Colors.white54,
      );
    } else if (message.status == MessageStatus.SUCCESS) {
      return Icon(
        Icons.done,
        size: 16,
        color: Colors.white54,
      );
    } else if (message.status == MessageStatus.PROGRESS) {
      return Icon(
        Icons.access_time,
        size: 14,
        color: Colors.white54,
      );
    } else if (message.status == MessageStatus.FAIL) {
      return Icon(
        Icons.warning,
        size: 14,
        color: Colors.red,
      );
    }
    return SizedBox.shrink();
  }

  bool _isUserOnline(String userId) {
    // Mock online status - replace with actual online status data
    final onlineUsers = {'user1', 'user3', 'admin'};
    return onlineUsers.contains(userId);
  }

  void _showReadReceipts(Message message) {
    // Mock read receipt data - replace with actual data
    final readBy = [
      {'name': 'Alice Johnson', 'time': '10:30 AM', 'avatar': 'https://i.pravatar.cc/150?img=1'},
      {'name': 'Bob Smith', 'time': '10:32 AM', 'avatar': 'https://i.pravatar.cc/150?img=2'},
    ];
    
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Read by ${readBy.length} members',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            ...readBy.map((reader) => ListTile(
              leading: CircleAvatar(
                radius: 20.r,
                backgroundImage: NetworkImage(reader['avatar']!),
              ),
              title: Text(reader['name']!),
              trailing: Text(
                reader['time']!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12.sp,
                ),
              ),
            )),
          ],
        ),
      ),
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

  void _openFilePreview(File file, String fileType) {
    Get.to(() => FilePreviewScreen(
      file: file,
      fileName: file.path.split('/').last,
      fileType: fileType,
    ));
  }

  void _openNetworkFilePreview(String url, String fileType) {
    Get.to(() => FilePreviewScreen(
      networkUrl: url,
      fileName: url.split('/').last,
      fileType: fileType,
    ));
  }

  String _getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return 'image/$extension';
      case 'mp4':
      case 'mov':
      case 'avi':
        return 'video/$extension';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      default:
        return 'application/octet-stream';
    }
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
