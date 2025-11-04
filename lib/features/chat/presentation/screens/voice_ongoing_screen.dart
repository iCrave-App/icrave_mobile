
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/audio_tool_bar.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VoiceOngoingScreen extends StatelessWidget {
  VoiceOngoingScreen({super.key}) {
    final PotentialMatch userData = Get.arguments['userData'];
    final bool isInitiator = Get.arguments['isInitiator'] ?? false;
    final String? callId = Get.arguments['callId'] as String?;
    final String? channelName = Get.arguments['channelName'] as String?;
    final String? token = Get.arguments['token'] as String?;

    if (!Get.isRegistered<VoiceCallController>()) {
      Get.put(VoiceCallController(
        userData: userData,
        isInitiator: isInitiator,
        initialCallId: callId,
        overrideChannelName: channelName,
        overrideToken: token,
      ));
    }
  }

  static const String path = '/voiceongoingscreen';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VoiceCallController>();

    return Scaffold(
      backgroundColor: CraveColors.white.withOpacity(0.85),
      body: SafeArea(
        child: Obx(
          () => Stack(
            children: [
              _buildMainContent(controller, context),
              _buildToolbar(controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(VoiceCallController controller, BuildContext context) {
    final pictures = controller.userData.profile.pictures;
    final imageUrl = pictures.isNotEmpty ? _sanitizeUrl(pictures.first.url) : '';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildUserAvatar(imageUrl),
          SizedBox(height: 12.h),
          Text(
            controller.userData.profile.firstName,
            style: CraveTextStyles.body2(context)
                .copyWith(color: CraveColors.dark_red, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8.h),
          controller.isRemoteJoined.value
              ? _callTimer(controller, context)
              : _connectionStatus(controller, context),
        ],
      ),
    );
  }

  Widget _buildUserAvatar(String imageUrl) {
    return CircleAvatar(
      backgroundColor: CraveColors.dark_red,
      radius: 56.r,
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Icon(PhosphorIcons.person(PhosphorIconsStyle.light), color: Colors.white, size: 40.sp),
                errorWidget: (context, url, error) =>
                    Icon(PhosphorIcons.person(PhosphorIconsStyle.light), color: Colors.white, size: 40.sp),
              )
            : Icon(
                PhosphorIcons.person(PhosphorIconsStyle.light),
                color: Colors.white,
                size: 40.sp,
              ),
      ),
    );
  }

  Widget _callTimer(VoiceCallController controller, BuildContext context) {
    final duration = controller.elapsedTime.value;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Column(
      children: [
        Text(
          '$minutes:$seconds',
          style:
              CraveTextStyles.body2(context).copyWith(color: CraveColors.dark_red, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 24.h),
        Image.asset(
          '${CraveConstants.baseImg}/audio_signal.png',
          width: 280.w,
          height: 60.h,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  Widget _connectionStatus(VoiceCallController controller, BuildContext context) {
    return Text(
      controller.callState.value,
      style: CraveTextStyles.caption1(context).copyWith(color: CraveColors.dark_red),
    );
  }

  Widget _buildToolbar(VoiceCallController controller) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Obx(
        () => AudioToolBar(
          isMuted: controller.isMuted.value,
          isSpeaker: controller.isSpeaker.value,
          onMute: controller.toggleMute,
          onSpeaker: controller.toggleSpeaker,
          onEndCall: controller.endCall,
        ),
      ),
    );
  }

  String _sanitizeUrl(String url) {
    if (url.isEmpty) {
      return url;
    }
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }
}
