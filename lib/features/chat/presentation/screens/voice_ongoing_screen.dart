import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/audio_tool_bar.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VoiceOngoingScreen extends StatelessWidget {
  static String path = "/voiceongoingscreen";
  final PotentialMatch userData = Get.arguments['userData'];
  final bool isInitiator = Get.arguments['isInitiator'];

  VoiceOngoingScreen({super.key}) {
    Get.put(VoiceCallController(userData: userData, isInitiator: isInitiator));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CraveColors.white.withOpacity(0.8),
      body: GetBuilder<VoiceCallController>(
        builder: (controller) => Stack(
          children: [
            _buildMainContent(controller, context),
            _buildToolbar(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(VoiceCallController controller, context) {
    return Positioned.fill(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildUserAvatar(userData.profile.pictures.first.url ?? ""),
          SizedBox(height: 10.h),
          Text(
            userData.profile.firstName,
            style: CraveTextStyles.body2(context).copyWith(
                color: CraveColors.dark_red, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 3.h),
          Obx(
            () => controller.hasConnected.value
                ? _callTimer(controller, context)
                : _connectionStatus(controller, context),
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar(String pictureUrl) {
    return CircleAvatar(
      backgroundColor: CraveColors.dark_red,
      radius: 50.r,
      child: pictureUrl.isNotEmpty && pictureUrl != null
          ? CachedNetworkImage(
              imageUrl: pictureUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Icon(PhosphorIcons.person(PhosphorIconsStyle.light)),
              errorWidget: (context, url, error) =>
                  Icon(PhosphorIcons.plugsConnected(PhosphorIconsStyle.light)),
            )
          : Icon(PhosphorIcons.person(PhosphorIconsStyle.light)),
    );
  }

  Widget _callTimer(VoiceCallController controller, context) {
    return Column(
      children: [
        Text(
          _formatDuration(controller.elapsedTime.value),
          style: CraveTextStyles.body2(context)
              .copyWith(color: CraveColors.dark_red),
        ),
        SizedBox(height: 20.h),
        Image.asset(
          "${CraveConstants.baseImg}/audio_signal.png",
          width: 320.w,
          height: 64.h,
        )
      ],
    );
  }

  Widget _connectionStatus(VoiceCallController controller, context) {
    return Text(
      controller.callState.value,
      style: CraveTextStyles.caption1(context)
          .copyWith(color: CraveColors.dark_red),
    );
  }

  Widget _buildToolbar(
    VoiceCallController controller,
  ) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: AudioToolBar(
          isMuted: controller.isMuted.value,
          isSpeaker: controller.isSpeaker.value,
          onMute: controller.toggleMute,
          onSpeaker: controller.toggleSpeaker,
          onEndCall: controller.endCall,
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}';
  }
}
