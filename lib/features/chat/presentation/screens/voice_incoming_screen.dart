import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/models/voice_call_invite.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_invitation_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VoiceIncomingScreen extends StatelessWidget {
  static const String path = '/voiceIncomingScreen';

  VoiceIncomingScreen({super.key});

  final VoiceCallInvitationController invitationController =
      Get.find<VoiceCallInvitationController>();

  @override
  Widget build(BuildContext context) {
    final VoiceCallInvite invite = Get.arguments['invite'] as VoiceCallInvite;
    return Scaffold(
      backgroundColor: CraveColors.dark_red,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeader(context),
              SizedBox(height: 48.h),
              _buildCallerAvatar(invite),
              SizedBox(height: 24.h),
              _buildCallerName(context, invite),
              SizedBox(height: 12.h),
              Text(
                'Incoming voice call…',
                style: CraveTextStyles.caption1(context)
                    .copyWith(color: Colors.white70, fontSize: 14.sp),
              ),
              SizedBox(height: 64.h),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: IconButton(
        icon: Icon(
          PhosphorIcons.x(PhosphorIconsStyle.light),
          color: Colors.white,
          size: 28.sp,
        ),
        onPressed: invitationController.declineInvite,
      ),
    );
  }

  Widget _buildCallerAvatar(VoiceCallInvite invite) {
    final avatar = invite.callerAvatarUrl;
    return CircleAvatar(
      radius: 70.r,
      backgroundColor: Colors.white.withOpacity(0.2),
      child: ClipOval(
        child: avatar != null && avatar.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: avatar,
                fit: BoxFit.cover,
                width: 140.w,
                height: 140.h,
              )
            : Icon(
                PhosphorIcons.user(PhosphorIconsStyle.light),
                color: Colors.white,
                size: 64.sp,
              ),
      ),
    );
  }

  Widget _buildCallerName(BuildContext context, VoiceCallInvite invite) {
    return Text(
      invite.callerName,
      style: CraveTextStyles.headLine1(context)
          .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _roundButton(
          color: Colors.redAccent,
          icon: PhosphorIcons.phoneSlash(PhosphorIconsStyle.fill),
          onTap: invitationController.declineInvite,
        ),
        _roundButton(
          color: Colors.greenAccent,
          icon: PhosphorIcons.phoneCall(PhosphorIconsStyle.fill),
          onTap: invitationController.acceptInvite,
        ),
      ],
    );
  }

  Widget _roundButton({
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72.w,
        height: 72.w,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 32.sp,
        ),
      ),
    );
  }
}
