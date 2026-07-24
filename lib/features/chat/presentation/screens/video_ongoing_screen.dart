
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/video_tool_bar.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';

class VideoOngoingScreen extends StatelessWidget {
  VideoOngoingScreen({super.key}) {
    final PotentialMatch? userData = Get.arguments?['userData'] as PotentialMatch?;
    final bool isInitiator = Get.arguments?['isInitiator'] ?? false;
    final String? callId = Get.arguments?['callId'] as String?;
    final String? channelName = Get.arguments?['channelName'] as String?;
    final String? token = Get.arguments?['token'] as String?;

    if (userData != null && !Get.isRegistered<VideoCallController>()) {
      Get.put(VideoCallController(
        userData: userData,
        isInitiator: isInitiator,
        initialCallId: callId,
        overrideChannelName: channelName,
        overrideToken: token,
      ));
    }
  }

  static const String path = '/videoongoingscreen';

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<VideoCallController>()) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Call initialization failed',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    
    final controller = Get.find<VideoCallController>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Obx(() {
          if (!controller.isLocalJoined.value) {
            return Center(child: HeartBeatAnimation());
          }

          return Stack(
            children: [
              _buildVideoFeed(controller),
              _buildRemoteThumbs(controller),
              _buildTopStatus(controller, context),
              _buildToolbar(controller),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildVideoFeed(VideoCallController controller) {
    return Positioned.fill(
      child: Obx(() {
        if (controller.remoteUids.isNotEmpty) {
          return AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: controller.engine,
              canvas: VideoCanvas(uid: controller.remoteUids.first),
              connection: RtcConnection(channelId: controller.channelName),
              useFlutterTexture: true,
            ),
          );
        }

        if (!controller.isCameraOn.value) {
          return Container(
            color: Colors.black,
            alignment: Alignment.center,
            child: Icon(
              Icons.videocam_off,
              color: Colors.white70,
              size: 48.sp,
            ),
          );
        }

        return AgoraVideoView(
          controller: VideoViewController(
            rtcEngine: controller.engine,
            canvas: const VideoCanvas(
              uid: 0,
              sourceType: VideoSourceType.videoSourceCamera,
            ),
            useFlutterTexture: true,
          ),
        );
      }),
    );
  }

  Widget _buildRemoteThumbs(VideoCallController controller) {
    return Obx(() {
      if (controller.remoteUids.isEmpty || controller.channelName.isEmpty) {
        return const SizedBox.shrink();
      }

      if (!controller.isCameraOn.value) {
        return const SizedBox.shrink();
      }
      
      try {
        return Positioned(
          top: 16.h,
          right: 16.w,
          child: Container(
            width: 120.w,
            height: 160.h,
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: controller.engine,
                  canvas: const VideoCanvas(
                    uid: 0,
                    sourceType: VideoSourceType.videoSourceCamera,
                  ),
                  useFlutterTexture: true,
                ),
              ),
            ),
          ),
        );
      } catch (e) {
        return const SizedBox.shrink();
      }
    });
  }

  Widget _buildTopStatus(VideoCallController controller, BuildContext context) {
    return Positioned(
      top: 16.h,
      left: 16.w,
      child: Obx(
        () => Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            controller.callState.value,
            style: CraveTextStyles.caption1(context)
                .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(VideoCallController controller) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Obx(
          () => VideoToolBar(
            isMuted: controller.isMuted.value,
            isCameraOn: controller.isCameraOn.value,
            isSpeaker: controller.isSpeaker.value,
            onMute: controller.toggleMute,
            onSpeaker: controller.toggleSpeaker,
            onSwitchCamera: () { controller.switchCamera(); },
            onToggleCamera: () { controller.toggleCamera(); },
            onEndCall: controller.endCall,
          ),
        ),
      ),
    );
  }
}
