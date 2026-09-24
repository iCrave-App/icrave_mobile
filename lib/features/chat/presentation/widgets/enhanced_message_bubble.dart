import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/data/message_status.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_status_widget.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/online_status_indicator.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/voice_message_widget.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/video_message_widget.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/date_invitation_card.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/file_preview_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/file_utils.dart';
import 'package:intl/intl.dart';

class EnhancedMessageBubble extends StatelessWidget {
  final Message message;
  final String? senderAvatar;
  final String? senderName;
  final bool isGroupChat;
  final GroupMessageStatus? groupStatus;
  final bool isOnline;

  const EnhancedMessageBubble({
    Key? key,
    required this.message,
    this.senderAvatar,
    this.senderName,
    this.isGroupChat = false,
    this.groupStatus,
    this.isOnline = false,
  }) : super(key: key);

  bool get isSent => message.direction == MessageDirection.SEND;

  @override
  Widget build(BuildContext context) {
    final isDateInvite = message.body['actionType'] == 'date:invite' ||
        message.body['actionType'] == 'date:invite:accepted' ||
        message.body['actionType'] == 'date:invite:declined';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      child: Row(
        mainAxisAlignment: isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isSent && isGroupChat) ...[
            Padding(
              padding: EdgeInsets.only(right: 8.w, bottom: 4.h),
              child: UserAvatarWithStatus(
                avatarUrl: senderAvatar,
                isOnline: isOnline,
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
                MessageStatusWidget(
                  message: message,
                  isGroupChat: isGroupChat,
                  groupStatus: groupStatus,
                ),
              ],
            )
          else
            Flexible(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
              decoration: BoxDecoration(
                color: isSent ? CraveColors.dark_red : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18.r),
                  topRight: Radius.circular(18.r),
                  bottomLeft: isSent ? Radius.circular(18.r) : Radius.circular(4.r),
                  bottomRight: isSent ? Radius.circular(4.r) : Radius.circular(18.r),
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              margin: EdgeInsets.symmetric(vertical: 1.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isGroupChat && !isSent) ...[
                    Text(
                      senderName ?? message.senderId,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                        color: CraveColors.dark_red,
                      ),
                    ),
                    SizedBox(height: 4.h),
                  ],
                  _buildMessageContent(context),
                  SizedBox(height: 4.h),
                  MessageStatusWidget(
                    message: message,
                    isGroupChat: isGroupChat,
                    groupStatus: groupStatus,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context) {
    switch (message.type) {
      case MessageType.IMAGE:
        return _buildImageContent();
      case MessageType.FILE:
        return _buildFileContent();
      case MessageType.VOICE:
        return VoiceMessageWidget(message: message);
      case MessageType.VIDEO:
        return _buildVideoContent();
      default:
        return _buildTextContent();
    }
  }

  Widget _buildImageContent() {
    final localFile = _getLocalFile(preferImage: true);
    if (localFile != null) {
      return GestureDetector(
        onTap: () => _openFilePreview(localFile, 'image/jpeg'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.file(
            localFile,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
          ),
        ),
      );
    }

    final remotePath = _getRemotePath(['thumbnailRemotePath', 'remotePath', 'remoteUrl']);
    if (remotePath != null) {
      return GestureDetector(
        onTap: () => _openNetworkFilePreview(remotePath, 'image/jpeg'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.network(
            remotePath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
          ),
        ),
      );
    }

    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: 200.w,
      height: 150.h,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image, size: 40.sp, color: Colors.grey[600]),
          SizedBox(height: 8.h),
          Text(
            'Image not available',
            style: TextStyle(color: Colors.grey[600], fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildFileContent() {
    final displayName = _getDisplayName();
    final remotePath = _getRemotePath(['remotePath', 'remoteUrl']);
    final localFile = _getLocalFile();

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: isSent ? Colors.white.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getFileIcon(displayName),
            color: isSent ? Colors.white : Colors.grey[700],
            size: 24.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    color: isSent ? Colors.white : Colors.black87,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (message.body['fileSize'] != null)
                  Text(
                    _formatFileSize(message.body['fileSize']),
                    style: TextStyle(
                      color: isSent ? Colors.white70 : Colors.grey[600],
                      fontSize: 12.sp,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              remotePath != null ? Icons.download : Icons.open_in_new,
              color: isSent ? Colors.white : Colors.grey[700],
            ),
            onPressed: () {
              if (localFile != null) {
                _openFilePreview(localFile, _getFileType(displayName));
              } else if (remotePath != null) {
                _downloadFile(remotePath, displayName);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVideoContent() {
    final localFile = _getLocalFile();
    if (localFile != null) {
      return GestureDetector(
        onTap: () => _openFilePreview(localFile, 'video/mp4'),
        child: VideoMessageWidget(
          videoFile: localFile,
          isSent: isSent,
        ),
      );
    }

    final remotePath = _getRemotePath(['remotePath', 'remoteUrl']);
    if (remotePath != null) {
      return GestureDetector(
        onTap: () => _openNetworkFilePreview(remotePath, 'video/mp4'),
        child: _buildVideoPlaceholder(),
      );
    }

    return _buildVideoPlaceholder();
  }

  Widget _buildVideoPlaceholder() {
    return Container(
      width: 200.w,
      height: 150.h,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_outline, size: 50.sp, color: Colors.grey[600]),
          SizedBox(height: 8.h),
          Text(
            'Video message',
            style: TextStyle(color: Colors.grey[600], fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    return Text(
      message.text ?? '',
      style: TextStyle(
        color: isSent ? Colors.white : Colors.black,
        fontSize: 14.sp,
      ),
    );
  }

  File? _getLocalFile({bool preferImage = false}) {
    final potentialPaths = <String?>[
      if (preferImage && message.image != null) message.image!.path,
      message.body['localPath'] as String?,
      if (message.file != null) message.file!.path,
      if (!preferImage && message.image != null) message.image!.path,
    ];

    for (final path in potentialPaths) {
      if (path != null && path.isNotEmpty) {
        final file = File(path);
        if (file.existsSync()) return file;
      }
    }
    return null;
  }

  String? _getRemotePath(List<String> keys) {
    for (final key in keys) {
      final value = message.body[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  String _getDisplayName() {
    return _getRemotePath(['displayName', 'fileName']) ?? 'Attachment';
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'zip':
      case 'rar':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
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

  String _formatFileSize(dynamic size) {
    if (size == null) return '';
    final bytes = size is int ? size : int.tryParse(size.toString()) ?? 0;
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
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

  void _downloadFile(String url, String fileName) async {
    try {
      final file = await downloadFile(url, fileName, '');
      Get.snackbar('Success', 'Downloaded to ${file.path}');
    } catch (e) {
      Get.snackbar('Error', 'Failed to download file');
    }
  }
}