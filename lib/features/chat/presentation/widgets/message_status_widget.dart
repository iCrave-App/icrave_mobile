import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/data/message_status.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:intl/intl.dart';

class MessageStatusWidget extends StatelessWidget {
  final Message message;
  final bool isGroupChat;
  final GroupMessageStatus? groupStatus;

  const MessageStatusWidget({
    Key? key,
    required this.message,
    this.isGroupChat = false,
    this.groupStatus,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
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
          _buildStatusIcon(),
        ],
      ],
    );
  }

  Widget _buildStatusIcon() {
    if (isGroupChat && groupStatus != null) {
      return GestureDetector(
        onTap: () => _showReadReceipts(),
        child: _getGroupStatusIcon(),
      );
    }
    return _getSingleChatStatusIcon();
  }

  Widget _getGroupStatusIcon() {
    final status = groupStatus?.status ?? MessageDeliveryStatus.sending;
    final readCount = groupStatus?.readReceipts.length ?? 0;
    
    switch (status) {
      case MessageDeliveryStatus.failed:
        return Icon(Icons.error, size: 16.sp, color: Colors.red);
      case MessageDeliveryStatus.sending:
        return SizedBox(
          width: 14.sp,
          height: 14.sp,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white54,
          ),
        );
      case MessageDeliveryStatus.sent:
        return Icon(Icons.done, size: 16.sp, color: Colors.white54);
      case MessageDeliveryStatus.delivered:
        return Icon(Icons.done_all, size: 16.sp, color: Colors.white54);
      case MessageDeliveryStatus.read:
        return Stack(
          children: [
            Icon(Icons.done_all, size: 16.sp, color: Colors.green),
            if (readCount > 1)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$readCount',
                    style: TextStyle(
                      fontSize: 8.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
    }
  }

  Widget _getSingleChatStatusIcon() {
    if (message.hasRead) {
      return Icon(Icons.done_all, size: 16.sp, color: Colors.green);
    } else if (message.hasDeliverAck) {
      return Icon(Icons.done_all, size: 16.sp, color: Colors.white54);
    } else if (message.status == MessageStatus.SUCCESS) {
      return Icon(Icons.done, size: 16.sp, color: Colors.white54);
    } else if (message.status == MessageStatus.PROGRESS) {
      return SizedBox(
        width: 14.sp,
        height: 14.sp,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white54,
        ),
      );
    } else if (message.status == MessageStatus.FAIL) {
      return Icon(Icons.error, size: 16.sp, color: Colors.red);
    }
    return SizedBox.shrink();
  }

  void _showReadReceipts() {
    if (groupStatus?.readReceipts.isEmpty ?? true) return;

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
              'Read by ${groupStatus!.readReceipts.length} members',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            ...groupStatus!.readReceipts.map((receipt) => ListTile(
              leading: CircleAvatar(
                radius: 20.r,
                backgroundImage: receipt.userAvatar != null
                    ? NetworkImage(receipt.userAvatar!)
                    : null,
                child: receipt.userAvatar == null
                    ? Text(receipt.userName[0].toUpperCase())
                    : null,
              ),
              title: Text(receipt.userName),
              trailing: Text(
                DateFormat('HH:mm').format(receipt.readAt),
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
}