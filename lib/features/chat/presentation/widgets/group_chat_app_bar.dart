import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_conversation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_members_screen.dart';
// import 'package:icrave_mobile/features/gift/presentation/widgets/virtual_gift_bottom_sheet.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/live_stage_bottom_sheet.dart';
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

  const GroupChatAppBar({
    Key? key,
    required this.roomName,
    required this.roomAvatar,
    required this.memberCount,
    required this.groupId,
    this.isAdmin = false,
    required this.roomId,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(76.h);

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
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 8.h),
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
                    _buildLiveStageButton(context),
                    // SizedBox(width: 8.w),
                    // _buildGiftButton(context),
                    SizedBox(width: 8.w),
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
            /*
            _buildOptionTile(
              icon: PhosphorIcons.gift,
              title: 'Send Virtual Gift',
              onTap: () {
                Navigator.pop(context);
                VirtualGiftBottomSheet.show(
                  context,
                  recipients: [
                    GiftRecipient(
                      id: roomId,
                      name: roomName,
                      avatar: roomAvatar,
                      role: 'Room Host',
                    ),
                  ],
                  roomId: roomId,
                );
              },
            ),
            */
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

  Widget _buildLiveStageButton(BuildContext context) {
    if (!Get.isRegistered<LiveAudioController>()) {
      Get.put(LiveAudioController());
    }
    final liveCtrl = Get.find<LiveAudioController>();

    return Obx(() {
      final isThisRoomActive = liveCtrl.isLiveActive.value && liveCtrl.activeRoomId.value == roomId;

      return GestureDetector(
        onTap: () => _handleLiveStageTap(context),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            gradient: isThisRoomActive
                ? const LinearGradient(colors: [Color(0xFFFF2A54), Color(0xFFFF6584)])
                : null,
            color: isThisRoomActive ? null : Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isThisRoomActive ? Colors.white70 : Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                isThisRoomActive ? PhosphorIcons.broadcast(PhosphorIconsStyle.fill) : PhosphorIcons.microphone(PhosphorIconsStyle.bold),
                color: Colors.white,
                size: 16.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                isThisRoomActive ? "STAGE" : "LIVE",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  /*
  Widget _buildGiftButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        VirtualGiftBottomSheet.show(
          context,
          recipients: [
            GiftRecipient(
              id: roomId,
              name: roomName,
              avatar: roomAvatar,
              role: 'Room Host',
            ),
          ],
          roomId: roomId,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🎁", style: TextStyle(fontSize: 14)),
            SizedBox(width: 4.w),
            Text(
              "GIFT",
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
  */

  void _handleLiveStageTap(BuildContext context) {
    if (!Get.isRegistered<LiveAudioController>()) {
      Get.put(LiveAudioController());
    }
    final liveCtrl = Get.find<LiveAudioController>();

    if (liveCtrl.isLiveActive.value && liveCtrl.activeRoomId.value == roomId) {
      LiveStageBottomSheet.show(context);
    } else {
      _showLiveStageDialog(context, liveCtrl);
    }
  }

  void _showLiveStageDialog(BuildContext context, LiveAudioController liveCtrl) {
    final titleCtrl = TextEditingController(text: "$roomName Live");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF140D11),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 20.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                const Text("🎙️", style: TextStyle(fontSize: 24)),
                SizedBox(width: 8.w),
                Text(
                  "iCrave Live Stage",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              "Broadcast live voice in $roomName for listeners and invite members to speak on mic.",
              style: TextStyle(color: Colors.white70, fontSize: 13.sp),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: titleCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Stage Topic / Title",
                labelStyle: const TextStyle(color: Colors.white60),
                hintText: "e.g. Late Night Hangout",
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: Colors.white.withOpacity(0.06),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: CraveColors.primaryColor.withOpacity(0.4)),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  final title = titleCtrl.text.trim().isNotEmpty ? titleCtrl.text.trim() : "$roomName Live";
                  final success = await liveCtrl.startLiveStage(
                    roomId,
                    roomName,
                    title,
                  );
                  if (success && context.mounted) {
                    LiveStageBottomSheet.show(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: CraveColors.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                ),
                icon: const Icon(Icons.mic, color: Colors.white),
                label: Text(
                  "Go Live on Mic",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
