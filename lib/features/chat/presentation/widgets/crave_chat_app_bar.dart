import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CraveChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final PotentialMatch userData;
  final bool isOnline;

  CraveChatAppBar({
    Key? key,
    required this.userData,
    required this.isOnline,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(70.h);

  @override
  Widget build(BuildContext context) {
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
            // Background Image
            Image.asset(
              "${CraveConstants.baseImg}/rounded_app_bar_bg.jpeg",
              fit: BoxFit.cover,
              width: double.infinity,
            ),
            // Red Overlay
            Container(
              decoration: BoxDecoration(
                color: CraveColors.dark_red.withOpacity(0.9),
              ),
            ),
            // AppBar Content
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
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: math.min(20.r, 20),
                        backgroundColor: Colors.transparent,
                        child: ClipOval(
                          child: _buildAvatar(userData),
                        ),
                      ),
                    ),
                    SizedBox(width: math.min(12.w, 12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            userData.profile.firstName,
                            style: CraveTextStyles.body1(context).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: math.min(16.sp, 16),
                              color: Colors.white,
                              height: 1.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: math.min(2.h, 2)),
                          _buildOnlineStatus(context),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildActionButton(
                          onTap: () => NavigationService().push(
                            page: VideoOngoingScreen.path,
                            arguments: {'userData': userData, 'isInitiator': true},
                          ),
                          icon: PhosphorIcons.videoCamera,
                        ),
                        SizedBox(width: 4.w),
                        _buildActionButton(
                          onTap: () => NavigationService().push(
                            page: VoiceOngoingScreen.path,
                            arguments: {'userData': userData, 'isInitiator': true},
                          ),
                          icon: PhosphorIcons.phoneCall,
                        ),
                        SizedBox(width: 4.w),
                        _buildActionButton(
                          onTap: () => _showMoreOptions(context),
                          icon: PhosphorIcons.dotsThreeVertical,
                        ),
                      ],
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

  Widget _buildOnlineStatus(BuildContext context) {
    if (Get.isRegistered<ConversationController>()) {
      final controller = Get.find<ConversationController>();
      return Obx(() {
        if (controller.isUserOnline.value) {
          return online(context);
        } else if (controller.lastSeenTime.value.isNotEmpty) {
          return lastSeen(context, controller.lastSeenTime.value);
        } else {
          return lastSeen(context, 'last seen recently');
        }
      });
    }
    return lastSeen(context, 'last seen recently');
  }

  Widget online(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
            boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 4, spreadRadius: 1)],
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          "Online",
          style: CraveTextStyles.caption1(context).copyWith(
            fontSize: math.min(12.sp, 12),
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.9),
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget lastSeen(BuildContext context, String lastSeen) {
    final text = lastSeen.startsWith('last seen') ? lastSeen : "Last seen $lastSeen";
    return Flexible(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          text,
          style: CraveTextStyles.caption1(context).copyWith(
            fontSize: math.min(12.sp, 12),
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.8),
            height: 1.2,
          ),
          maxLines: 1,
        ),
      ),
    );
  }

  Widget _buildActionButton({required VoidCallback onTap, required PhosphorIconData Function(PhosphorIconsStyle) icon}) {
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

  Widget _buildAvatar(PotentialMatch userData) {
    if (userData.profile.pictures.isEmpty) {
      return _fallbackAvatar();
    }

    final url = _sanitizeUrl(userData.profile.pictures.first.url);
    if (url == null || url.isEmpty) {
      return _fallbackAvatar();
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: 38.w,
      height: 38.h,
      errorWidget: (_, __, ___) => _fallbackAvatar(),
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      color: CraveColors.dark_red,
      alignment: Alignment.center,
      child: Icon(
        PhosphorIcons.user(PhosphorIconsStyle.light),
        color: Colors.white,
        size: 18.sp,
      ),
    );
  }

  String? _sanitizeUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  void _showMoreOptions(BuildContext context) {
    final ctrl = Get.isRegistered<ConversationController>()
        ? Get.find<ConversationController>()
        : null;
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
              icon: PhosphorIcons.userMinus,
              title: 'Unmatch',
              onTap: () {
                Navigator.pop(context);
                _handleUnmatch(context);
              },
            ),
            _buildOptionTile(
              icon: PhosphorIcons.prohibit,
              title: 'Block User',
              onTap: () {
                Navigator.pop(context);
                _handleBlock(context);
              },
            ),
            ctrl != null
                ? Obx(() => _buildOptionTile(
                      icon: PhosphorIcons.flag,
                      title: ctrl.isReportedByMe.value
                          ? 'Already Reported'
                          : 'Report User',
                      disabled: ctrl.isReportedByMe.value,
                      onTap: ctrl.isReportedByMe.value
                          ? () => Navigator.pop(context)
                          : () {
                              Navigator.pop(context);
                              _handleReport(context);
                            },
                    ))
                : _buildOptionTile(
                    icon: PhosphorIcons.flag,
                    title: 'Report User',
                    onTap: () {
                      Navigator.pop(context);
                      _handleReport(context);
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
    bool disabled = false,
  }) {
    final color = disabled ? Colors.grey : CraveColors.dark_red;
    return ListTile(
      leading: PhosphorIcon(
        icon(PhosphorIconsStyle.light),
        color: color,
        size: 24.sp,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: disabled ? Colors.grey : null,
        ),
      ),
      onTap: onTap,
    );
  }

  void _handleUnmatch(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Container(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_remove,
                color: CraveColors.dark_red,
                size: 48.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                'Unmatch ${userData.profile.firstName}?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                'You won\'t be able to message each other anymore.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CraveColors.dark_red,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        NavigationService().pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CraveColors.dark_red,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Unmatch',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBlock(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Are you sure you want to block ${userData.profile.firstName}? They will no longer be able to contact you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              showLoading();
              try {
                final service = Get.find<MatchesService>();
                await service.blockUser({
                  'targetUserId': userData.matchUserId,
                  'reason': 'Blocked from chat',
                });
                await ConversationController.persistBlock(
                    userData.profile.agoraUsername);
                if (Get.isRegistered<ConversationController>()) {
                  Get.find<ConversationController>().isBlockedByMe.value = true;
                }
                if (Get.isRegistered<ChatController>()) {
                  final chatCtrl = Get.find<ChatController>();
                  unawaited(chatCtrl.fetchNewMatches());
                  unawaited(chatCtrl.fetchChats());
                }
                NavigationService().pop();
              } catch (_) {
                showError("Failed to block user. Please try again.");
              } finally {
                hideLoading();
              }
            },
            child: const Text('Block', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handleReport(BuildContext context) {
    // (label shown to user, enum value sent to API)
    const reasons = [
      ('Harassment or Bullying', 'harassment_or_bullying'),
      ('Inappropriate Content', 'inappropriate_content'),
      ('Spam or Scam', 'spam_or_scam'),
      ('Fake Profile', 'fake_profile'),
      ('Underage User', 'underage_user'),
      ('Other', 'other'),
    ];
    String? selectedValue;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Report ${userData.profile.firstName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: reasons.map((r) => RadioListTile<String>(
              title: Text(r.$1, style: const TextStyle(fontSize: 14)),
              value: r.$2,
              groupValue: selectedValue,
              dense: true,
              onChanged: (v) => setState(() => selectedValue = v),
            )).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: selectedValue == null ? null : () async {
                Navigator.pop(context);
                showLoading();
                try {
                  final service = Get.find<MatchesService>();
                  await service.reportUser({
                    'targetUserId': userData.matchUserId,
                    'reason': selectedValue,
                  });
                  await ConversationController.persistReport(
                      userData.profile.agoraUsername);
                  if (Get.isRegistered<ConversationController>()) {
                    Get.find<ConversationController>().isReportedByMe.value =
                        true;
                  }
                  if (Get.isRegistered<ChatController>()) {
                    final chatCtrl = Get.find<ChatController>();
                    unawaited(chatCtrl.fetchNewMatches());
                    unawaited(chatCtrl.fetchChats());
                  }
                  NavigationService().pop();
                  showSuccess('Report submitted. We will review it within 24 hours.');
                } catch (_) {
                  showError('Failed to submit report. Please try again.');
                } finally {
                  hideLoading();
                }
              },
              child: const Text('Submit Report', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollingText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _ScrollingText({required this.text, required this.style});

  @override
  State<_ScrollingText> createState() => _ScrollingTextState();
}

class _ScrollingTextState extends State<_ScrollingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_animation.value * 10, 0),
          child: Text(
            widget.text,
            style: widget.style,
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        );
      },
    );
  }


}
