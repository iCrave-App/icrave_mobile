import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/group_members_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/online_status_indicator.dart';
import 'package:icrave_mobile/features/rooms/domain/service/room_management_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class GroupMembersScreen extends StatelessWidget {
  static const String path = "/groupmembersscreen";
  
  final String groupId = Get.arguments['groupId'];
  final String roomName = Get.arguments['roomName'];
  final String roomAvatar = Get.arguments['roomAvatar'];
  final bool isAdmin = Get.arguments['isAdmin'] ?? false;
  final bool showRemoveOptions = Get.arguments['showRemoveOptions'] ?? false;

  GroupMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GroupMembersController(groupId: groupId));

    return Scaffold(
      appBar: CraveRoundedAppBar(
        headerText: roomName,
        subText: "Room Members",
        appBarWidget: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: 24.sp,
          ),
        ),
      ),
      body: Column(
        children: [
          // Room Info Section
          Container(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40.r,
                  backgroundColor: CraveColors.dark_red.withOpacity(0.1),
                  child: ClipOval(
                    child: _buildRoomAvatar(),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  roomName,
                  style: CraveTextStyles.title2(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Obx(() => Text(
                  '${controller.members.length} members',
                  style: CraveTextStyles.body2(context).copyWith(
                    color: Colors.grey[600],
                  ),
                )),
              ],
            ),
          ),
          
          Divider(height: 1.h, color: Colors.grey[300]),
          
          // Members List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (controller.members.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PhosphorIcon(
                        PhosphorIcons.users(PhosphorIconsStyle.light),
                        size: 48.sp,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No members found',
                        style: CraveTextStyles.body1(context).copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return ListView.builder(
                itemCount: controller.members.length,
                itemBuilder: (context, index) {
                  final member = controller.members[index];
                  return _buildMemberTile(context, member, controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomAvatar() {
    if (roomAvatar.isEmpty) {
      return Container(
        width: 80.r,
        height: 80.r,
        color: CraveColors.dark_red.withOpacity(0.1),
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.users(PhosphorIconsStyle.light),
          color: CraveColors.dark_red,
          size: 32.sp,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: roomAvatar,
      fit: BoxFit.cover,
      width: 80.r,
      height: 80.r,
      errorWidget: (_, __, ___) => Container(
        width: 80.r,
        height: 80.r,
        color: CraveColors.dark_red.withOpacity(0.1),
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.users(PhosphorIconsStyle.light),
          color: CraveColors.dark_red,
          size: 32.sp,
        ),
      ),
    );
  }

  Widget _buildMemberTile(BuildContext context, GroupMember member, GroupMembersController controller) {
    return ListTile(
      leading: UserAvatarWithStatus(
        avatarUrl: member.avatar,
        isOnline: member.isOnline,
        radius: 24,
        fallbackText: member.name,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              member.name,
              style: CraveTextStyles.body1(context).copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (member.isAdmin)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: CraveColors.dark_red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Admin',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: CraveColors.dark_red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      subtitle: member.isOnline
          ? Row(
              children: [
                Container(
                  width: 8.w,
                  height: 8.h,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  'Online',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.green,
                  ),
                ),
              ],
            )
          : Text(
              'Last seen ${member.lastSeen}',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
              ),
            ),
      trailing: (isAdmin && !member.isAdmin && showRemoveOptions)
          ? PopupMenuButton<String>(
              onSelected: (value) => _handleMemberAction(context, value, member, controller),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIcons.userMinus(PhosphorIconsStyle.light),
                        color: CraveColors.dark_red,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      const Text('Remove'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'makeAdmin',
                  child: Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIcons.crown(PhosphorIconsStyle.light),
                        color: Colors.amber,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      const Text('Make Admin'),
                    ],
                  ),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildMemberAvatar(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return Container(
        width: 48.r,
        height: 48.r,
        color: CraveColors.dark_red.withOpacity(0.1),
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.user(PhosphorIconsStyle.light),
          color: CraveColors.dark_red,
          size: 20.sp,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: avatar,
      fit: BoxFit.cover,
      width: 48.r,
      height: 48.r,
      errorWidget: (_, __, ___) => Container(
        width: 48.r,
        height: 48.r,
        color: CraveColors.dark_red.withOpacity(0.1),
        alignment: Alignment.center,
        child: PhosphorIcon(
          PhosphorIcons.user(PhosphorIconsStyle.light),
          color: CraveColors.dark_red,
          size: 20.sp,
        ),
      ),
    );
  }

  void _handleMemberAction(BuildContext context, String action, GroupMember member, GroupMembersController controller) {
    switch (action) {
      case 'remove':
        _showRemoveConfirmation(context, member, controller);
        break;
      case 'makeAdmin':
        _showMakeAdminConfirmation(context, member, controller);
        break;
    }
  }

  void _showRemoveConfirmation(BuildContext context, GroupMember member, GroupMembersController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Are you sure you want to remove ${member.name} from the room?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.removeMember(member.id);
            },
            child: Text(
              'Remove',
              style: TextStyle(color: CraveColors.dark_red),
            ),
          ),
        ],
      ),
    );
  }

  void _showMakeAdminConfirmation(BuildContext context, GroupMember member, GroupMembersController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Make Admin'),
        content: Text('Make ${member.name} an admin of this room?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.makeAdmin(member.id);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

