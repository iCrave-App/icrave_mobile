import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/video_tool_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class VideoOngoingScreen extends StatelessWidget {
  static String path = "/voiceongoingscreen";
  final String channelName;
  final String token;
  final UserData userData = Get.arguments['userData'];

  VideoOngoingScreen(
      {super.key, required this.channelName, required this.token}) {
    Get.put(
      VideoCallController(
        token: Get.arguments['token'],
        channelName: Get.arguments['channelName'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<VideoCallController>(
        builder: (controller) => Stack(
          children: [
            _buildVideoViews(controller),
            _buildControls(controller),
            _buildCallStatus(controller, context),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoViews(VideoCallController controller) {
    return Stack(
      children: [
        // Local preview
        AgoraVideoView(
            controller: VideoViewController(
          rtcEngine: controller.agoraEngine,
          canvas: const VideoCanvas(uid: 0),
        )),
        // Remote views
        ...controller.remoteUids
            .map(
              (uid) => Positioned(
                top: 20,
                right: 20,
                width: 120,
                height: 160,
                child: AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: controller.agoraEngine,
                    canvas: VideoCanvas(uid: uid),
                    connection:
                        RtcConnection(channelId: controller.channelName),
                  ),
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildControls(
    VideoCallController controller,
  ) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: VideoToolBar(
          isMuted: controller.isMuted.value,
          isSpeaker: controller.isSpeaker.value,
          onMute: controller.toggleMute,
          onSpeaker: controller.toggleSpeaker,
          onEndCall: controller.endCall,
          onSwitchCamera: controller.switchCamera,
          onToggleCamera: controller.toggleCamera,
        ),
      ),
    );
  }

  Widget _buildCallStatus(VideoCallController controller, context) {
    return Positioned(
      top: 40,
      left: 0,
      right: 0,
      child: Obx(() => Text(
            controller.callState.value,
            textAlign: TextAlign.center,
            style: CraveTextStyles.caption1(context)
                .copyWith(color: CraveColors.dark_red),
          )),
    );
  }
}
