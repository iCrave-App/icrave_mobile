
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VideoToolBar extends StatelessWidget {
  const VideoToolBar({
    super.key,
    required this.isMuted,
    required this.isCameraOn,
    required this.isSpeaker,
    required this.onMute,
    required this.onSpeaker,
    required this.onSwitchCamera,
    required this.onToggleCamera,
    required this.onEndCall,
  });

  final bool isMuted;
  final bool isCameraOn;
  final bool isSpeaker;
  final VoidCallback onMute;
  final VoidCallback onSpeaker;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleCamera;
  final VoidCallback onEndCall;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
    //  height: 160.h,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 18.h,
            left: 0,
            right: 0,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 8.w),
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.35),
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _actionButton(
                    icon: isMuted
                        ? PhosphorIcons.microphoneSlash(PhosphorIconsStyle.fill)
                        : PhosphorIcons.microphone(PhosphorIconsStyle.light),
                    label: isMuted ? 'Unmute' : 'Mute',
                    isActive: isMuted,
                    onPressed: onMute,
                  ),
                  _actionButton(
                    icon: PhosphorIcons.cameraRotate(PhosphorIconsStyle.light),
                    label: 'Switch',
                    onPressed: onSwitchCamera,
                  ),
                  InkResponse(
                    onTap: onEndCall,
                    radius: 44.r,
                    containedInkWell: true,
                    splashColor: CraveColors.reddish_orange.withOpacity(0.3),
                    child: CircleAvatar(
                      backgroundColor: CraveColors.dark_red,
                      radius: 36.r,
                      child: Icon(
                        PhosphorIcons.phoneDisconnect(PhosphorIconsStyle.fill),
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),
                  ),
                  _actionButton(
                    icon: isCameraOn
                        ? PhosphorIcons.videoCamera(PhosphorIconsStyle.light)
                        : PhosphorIcons.videoCameraSlash(PhosphorIconsStyle.fill),
                    label: isCameraOn ? 'Camera off' : 'Camera on',
                    isActive: !isCameraOn,
                    onPressed: onToggleCamera,
                  ),
                  _actionButton(
                    icon: isSpeaker
                        ? PhosphorIcons.speakerHigh(PhosphorIconsStyle.fill)
                        : PhosphorIcons.speakerHigh(PhosphorIconsStyle.light),
                    label: isSpeaker ? 'Speaker off' : 'Speaker on',
                    isActive: isSpeaker,
                    onPressed: onSpeaker,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required PhosphorIconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isActive = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkResponse(
          onTap: onPressed,
          radius: 25.r,
          containedInkWell: true,
          splashColor: CraveColors.reddish_orange.withOpacity(0.2),
          child: CircleAvatar(
            radius: 24.r,
            backgroundColor:
                isActive ? CraveColors.reddish_orange.withOpacity(0.18) : Colors.white10,
            child: Icon(
              icon,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }
}
