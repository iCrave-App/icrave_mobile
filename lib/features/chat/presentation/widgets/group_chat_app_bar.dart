import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_conversation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_members_screen.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class GroupChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String roomName;
  final String roomAvatar;
  final int memberCount;
  final String groupId;
  final String roomId;
  final bool isAdmin;
  final VoidCallback? onTriviaTap;

  const GroupChatAppBar({
    Key? key,
    required this.roomName,
    required this.roomAvatar,
    required this.memberCount,
    required this.groupId,
    this.isAdmin = false,
    required this.roomId,
    this.onTriviaTap,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(70.h);

  @override
  Widget build(BuildContext context) {
     final roomCtrl = Get.put(RoomsController());

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              "${CraveConstants.baseImg}/rounded_app_bar_bg.jpeg",
              fit: BoxFit.cover,
              width: double.infinity,
            ),
            Container(
              decoration: BoxDecoration(
                color: CraveColors.dark_red.withOpacity(0.9),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => NavigationService().pop(),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        child: SvgPicture.asset(
                          "${CraveConstants.baseSvg}/ArrowLeft.svg",
                          width: 24.w,
                          height: 24.h,
                          colorFilter: const ColorFilter.mode(
                              Colors.white, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () => _showRoomInfo(context),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 20.r,
                              backgroundColor: Colors.transparent,
                              child: ClipOval(
                                child: _buildRoomAvatar(),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                roomName,
                                style: CraveTextStyles.body1(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              GetBuilder<GroupConversationController>(
                                tag: 'group_controller_${groupId}',
                                builder: (controller) {
                                  final onlineCount = controller
                                          ?.onlineMembers.values
                                          .where((isOnline) => isOnline)
                                          .length ??
                                      0;
                                  return Text(
                                    '$memberCount members${onlineCount > 0 ? ' • $onlineCount online' : ''}',
                                    style: CraveTextStyles.caption1(context)
                                        .copyWith(
                                      fontSize: 12.sp,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (onTriviaTap != null) ...[
                      _buildActionButton(
                        onTap: onTriviaTap!,
                        icon: PhosphorIcons.brain,
                      ),
                      SizedBox(width: 8.w),
                    ],
                    _buildActionButton(
                      onTap: () => _showGroupOptions(context),
                      icon: PhosphorIcons.dotsThreeVertical,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomAvatar() {
    if (roomAvatar.isEmpty) {
      return Container(
        color: CraveColors.dark_red,
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.users(PhosphorIconsStyle.light),
          color: Colors.white,
          size: 18.sp,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: roomAvatar,
      fit: BoxFit.cover,
      width: 38.w,
      height: 38.h,
      errorWidget: (_, __, ___) => Container(
        color: CraveColors.dark_red,
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.users(PhosphorIconsStyle.light),
          color: Colors.white,
          size: 18.sp,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    required PhosphorIconData Function(PhosphorIconsStyle) icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: PhosphorIcon(
          icon(PhosphorIconsStyle.light),
          color: Colors.white,
          size: 20.sp,
        ),
      ),
    );
  }

  void _showRoomInfo(BuildContext context) {
    Get.to(
      () => GroupMembersScreen(),
      arguments: {
        'groupId': groupId,
        'roomId': roomId,
        'roomName': roomName,
        'roomAvatar': roomAvatar,
        'isAdmin': isAdmin,
      },
    );
  }

  void _showGroupOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOptionTile(
              icon: PhosphorIcons.users,
              title: 'View Members',
              onTap: () {
                Navigator.pop(context);
                _showRoomInfo(context);
              },
            ),
            if (isAdmin) ...[
              _buildOptionTile(
                icon: PhosphorIcons.userMinus,
                title: 'Remove Member',
                onTap: () {
                  Navigator.pop(context);
                  _showRemoveMemberDialog(context);
                },
              ),
              _buildOptionTile(
                icon: PhosphorIcons.prohibit,
                title: 'Moderate Chat',
                onTap: () {
                  Navigator.pop(context);
                  _showModerationOptions(context);
                },
              ),
            ],
            _buildOptionTile(
              icon: PhosphorIcons.signOut,
              title: 'Leave Room',
              onTap: () {
                Navigator.pop(context);
                _showLeaveRoomDialog(context);
              },
            ),
            _buildOptionTile(
              icon: PhosphorIcons.flag,
              title: 'Report Room',
              onTap: () {
                Navigator.pop(context);
                _showReportDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required PhosphorIconData Function(PhosphorIconsStyle) icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: PhosphorIcon(
        icon(PhosphorIconsStyle.light),
        color: CraveColors.dark_red,
        size: 24.sp,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showLeaveRoomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Leave Room',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to leave "$roomName"? You won\'t receive any more messages from this room.',
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _leaveRoom();
            },
            child: Text(
              'Leave',
              style: TextStyle(color: CraveColors.dark_red),
            ),
          ),
        ],
      ),
    );
  }

  void _showRemoveMemberDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: const Text('Select a member to remove from the room.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Get.to(
                () => GroupMembersScreen(),
                arguments: {
                  'groupId': groupId,
                  'roomName': roomName,
                  'roomAvatar': roomAvatar,
                  'isAdmin': isAdmin,
                  'showRemoveOptions': true,
                },
              );
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  void _showModerationOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Moderation Options',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16.h),
            _buildOptionTile(
              icon: PhosphorIcons.chatCircleSlash,
              title: 'Mute Room',
              onTap: () {
                Navigator.pop(context);
                // Implement mute functionality
              },
            ),
            _buildOptionTile(
              icon: PhosphorIcons.trash,
              title: 'Clear Messages',
              onTap: () {
                Navigator.pop(context);
                _showClearMessagesDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearMessagesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Messages'),
        content: const Text(
            'Are you sure you want to clear all messages in this room?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement clear messages functionality
            },
            child: Text(
              'Clear',
              style: TextStyle(color: CraveColors.dark_red),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Room'),
        content: Text('Report "$roomName" for inappropriate content?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement report functionality
            },
            child: Text(
              'Report',
              style: TextStyle(color: CraveColors.dark_red),
            ),
          ),
        ],
      ),
    );
  }

  int _getOnlineCount() {
    try {
      final controllerTag = 'group_controller_${groupId}';
      final controller =
          Get.find<GroupConversationController>(tag: controllerTag);
      return controller.onlineMembers.values
          .where((isOnline) => isOnline)
          .length;
    } catch (e) {
      return (memberCount * 0.6).round(); // Fallback to mock data
    }
  }

  void _leaveRoom() {
    try {
      final controller = Get.find<GroupConversationController>();
      controller.leaveRoom();
      NavigationService().pop();
    } catch (e) {
      NavigationService().pop();
    }
  }
}
