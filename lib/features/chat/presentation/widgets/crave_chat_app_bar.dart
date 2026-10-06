import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/propose_date_sheet.dart';
// import 'package:icrave_mobile/features/gift/presentation/widgets/virtual_gift_bottom_sheet.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CraveChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final PotentialMatch userData;
  final bool isOnline;
  final ConversationController? controller;

  CraveChatAppBar({
    Key? key,
    required this.userData,
    required this.isOnline,
    this.controller,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(76.h);

  @override
  Widget build(BuildContext context) {
    final photoCount = userData.profile.pictures.isNotEmpty
        ? userData.profile.pictures.length
        : 1;
    final locationLabel = _buildLocationLabel();

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0.5,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade200,
                width: 1.0,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
          child: Row(
            children: [
              // Back Button
              GestureDetector(
                onTap: () => NavigationService().pop(),
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  child: PhosphorIcon(
                    PhosphorIcons.arrowLeft(PhosphorIconsStyle.regular),
                    size: 22.sp,
                    color: Colors.black87,
                  ),
                ),
              ),
              SizedBox(width: 4.w),

              // Rounded thumbnail photo
              GestureDetector(
                onTap: () => Get.to(() => ProfileInfoScreen(potentialMatch: userData, showActionDock: false)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Container(
                    width: 46.w,
                    height: 46.h,
                    color: CraveColors.dark_red.withOpacity(0.08),
                    child: _buildAvatar(userData),
                  ),
                ),
              ),
              SizedBox(width: 10.w),

              // Match Profile Info
              Expanded(
                child: GestureDetector(
                  onTap: () => Get.to(() => ProfileInfoScreen(potentialMatch: userData, showActionDock: false)),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Name + Age + Verified badge + Online Dot
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              "${userData.profile.firstName}${userData.profile.age > 0 ? ', ${userData.profile.age}' : ''}",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                color: Colors.black87,
                                height: 1.2,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (userData.profile.isVerified) ...[
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.verified,
                              size: 15.sp,
                              color: const Color(0xFF007AFF),
                            ),
                          ],
                          SizedBox(width: 6.w),
                          _buildOnlineStatusDot(),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      // Location & Photo Count / Profile Preview Hint
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                            size: 11.sp,
                            color: CraveColors.dark_red,
                          ),
                          SizedBox(width: 3.w),
                          Flexible(
                            child: Text(
                              "$locationLabel • $photoCount photo${photoCount == 1 ? '' : 's'}",
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 13.sp,
                            color: Colors.grey[400],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Actions (Video Call, Voice Call, Options)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildActionButton(
                    onTap: () => NavigationService().push(
                      page: VideoOngoingScreen.path,
                      arguments: {'userData': userData, 'isInitiator': true},
                    ),
                    icon: PhosphorIcons.videoCamera,
                    color: CraveColors.dark_red,
                  ),
                  _buildActionButton(
                    onTap: () => NavigationService().push(
                      page: VoiceOngoingScreen.path,
                      arguments: {'userData': userData, 'isInitiator': true},
                    ),
                    icon: PhosphorIcons.phoneCall,
                    color: CraveColors.dark_red,
                  ),
                  _buildActionButton(
                    onTap: () {
                      final ctrl = controller ??
                          (Get.isRegistered<ConversationController>()
                              ? Get.find<ConversationController>()
                              : null);
                      ProposeDateSheet.show(
                        context,
                        recipientName: userData.profile.firstName,
                        controller: ctrl,
                        recipientUserData: userData,
                        channelId: userData.profile.agoraUsername,
                        recipientUserId: userData.id.isNotEmpty ? userData.id : userData.profile.id,
                      );
                    },
                    icon: PhosphorIcons.calendarHeart,
                    color: CraveColors.dark_red,
                  ),
                  _buildActionButton(
                    onTap: () => _showMoreOptions(context),
                    icon: PhosphorIcons.dotsThreeVertical,
                    color: Colors.black87,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildLocationLabel() {
    final genericAddress = LocationUtils.toGenericAddress(userData.profile.address);
    final hasValidAddress = genericAddress.isNotEmpty;

    if (hasValidAddress && userData.distance > 0) {
      return '$genericAddress • ${userData.distance} km away';
    } else if (hasValidAddress) {
      return genericAddress;
    } else if (userData.distance > 0) {
      return '${userData.distance} km away';
    } else {
      return 'Nearby';
    }
  }

  Widget _buildOnlineStatusDot() {
    if (Get.isRegistered<ConversationController>()) {
      final controller = Get.find<ConversationController>();
      return Obx(() {
        final online = controller.isUserOnline.value;
        return Container(
          width: 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: online ? const Color(0xFF34C759) : Colors.grey[400],
            boxShadow: online
                ? [
                    BoxShadow(
                      color: const Color(0xFF34C759).withOpacity(0.4),
                      blurRadius: 3,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
        );
      });
    }
    return Container(
      width: 8.w,
      height: 8.h,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF34C759),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    required PhosphorIconData Function(PhosphorIconsStyle) icon,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(7.w),
        margin: EdgeInsets.symmetric(horizontal: 2.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade100,
        ),
        child: PhosphorIcon(
          icon(PhosphorIconsStyle.regular),
          color: color,
          size: 19.sp,
        ),
      ),
    );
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
              icon: PhosphorIcons.calendarHeart,
              title: 'Propose a Date 📅',
              onTap: () {
                final ctrl = controller ??
                    (Get.isRegistered<ConversationController>()
                        ? Get.find<ConversationController>()
                        : null);
                Navigator.pop(context);
                ProposeDateSheet.show(
                  context,
                  recipientName: userData.profile.firstName,
                  controller: ctrl,
                  recipientUserData: userData,
                  channelId: userData.profile.agoraUsername,
                  recipientUserId: userData.id.isNotEmpty ? userData.id : userData.profile.id,
                );
              },
            ),
            /*
            _buildOptionTile(
              icon: PhosphorIcons.gift,
              title: 'Send Virtual Gift 🎁',
              onTap: () {
                Navigator.pop(context);
                final pictures = userData.profile.pictures;
                final avatar = (pictures.isNotEmpty) ? pictures[0].url : '';
                VirtualGiftBottomSheet.show(
                  context,
                  recipients: [
                    GiftRecipient(
                      id: userData.id,
                      name: userData.profile.firstName,
                      avatar: avatar,
                      role: 'Your Match',
                    ),
                  ],
                );
              },
            ),
            */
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
