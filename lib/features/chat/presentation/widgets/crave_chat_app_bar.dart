import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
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
  Size get preferredSize => Size.fromHeight(65.h);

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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          NavigationService().pop();
                        },
                        icon: SvgPicture.asset(
                          "${CraveConstants.baseSvg}/ArrowLeft.svg",
                          width: 20.w,
                          height: 20.h,
                        ),
                      ),
                      CircleAvatar(
                        radius: 19.r,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: userData.profile.pictures.first.url,
                            fit: BoxFit.cover,
                            width: 38.w,
                            height: 38.h,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Name and Status
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              userData.profile.firstName,
                              style: CraveTextStyles.body1(context).copyWith(
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            isOnline
                                ? online(context)
                                : lastSeen(context, "4:49pm"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        trailingIcons(() {
          NavigationService().push(
            page: VideoOngoingScreen.path,
            arguments: {
              'userData': userData,
            },
          );
        }, PhosphorIcons.videoCamera),
        trailingIcons(() {
          // Start a call

          NavigationService().push(
            page: VoiceOngoingScreen.path,
            arguments: {
              'userData': userData,
              'isInitiator': true,
            },
          );
        }, PhosphorIcons.phoneCall),
        trailingIcons(() {}, PhosphorIcons.dotsThreeVertical),
      ],
    );
  }

  Widget online(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.h,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          "Online",
          style: CraveTextStyles.caption1(context).copyWith(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget lastSeen(BuildContext context, String lastSeen) {
    return Row(
      children: [
        Text(
          "Last seen: $lastSeen",
          style: CraveTextStyles.caption1(context).copyWith(
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget trailingIcons(onTap, icon) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.black.withOpacity(0.3),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: PhosphorIcon(
          icon(PhosphorIconsStyle.light),
          color: CraveColors.white,
          size: 28,
        ),
      ),
    );
  }
}
