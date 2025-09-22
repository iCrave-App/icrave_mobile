import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AudioToolBar extends StatelessWidget {
  final bool isMuted;
  final bool isSpeaker;
  final VoidCallback onMute;
  final VoidCallback onSpeaker;
  final VoidCallback onEndCall;

  const AudioToolBar({
    super.key,
    required this.isMuted,
    required this.isSpeaker,
    required this.onMute,
    required this.onSpeaker,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140.h,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 44.h,
            left: 0,
            right: 0,
            child: Container(
              height: 48.h,
              margin: EdgeInsets.symmetric(horizontal: 24.w),
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              decoration: BoxDecoration(
                color: CraveColors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _iconButton(
                    onPressed: onMute,
                    icon: isMuted
                        ? PhosphorIcons.microphoneSlash(PhosphorIconsStyle.fill)
                        : PhosphorIcons.microphone(PhosphorIconsStyle.light),
                    isActive: isMuted,
                    tooltip: isMuted ? 'Unmute' : 'Mute',
                  ),
                  _iconButton(
                    onPressed: onSpeaker,
                    icon: isSpeaker
                        ? PhosphorIcons.speakerHigh(PhosphorIconsStyle.fill)
                        : PhosphorIcons.speakerHigh(PhosphorIconsStyle.light),
                    isActive: isSpeaker,
                    tooltip: isSpeaker ? 'Disable speaker' : 'Enable speaker',
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 40.h,
            child: _endCallButton(),
          ),
        ],
      ),
    );
  }

  Widget _iconButton({
    required VoidCallback onPressed,
    required PhosphorIconData icon,
    required bool isActive,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: 32.r,
        containedInkWell: true,
        splashColor: CraveColors.reddish_orange.withOpacity(0.2),
        child: CircleAvatar(
          radius: 24.r,
          backgroundColor:
              isActive ? CraveColors.reddish_orange.withOpacity(0.15) : Colors.transparent,
          child: Icon(
            icon,
            color: CraveColors.dark_red,
            size: 24.sp,
          ),
        ),
      ),
    );
  }

  Widget _endCallButton() {
    return InkResponse(
      onTap: onEndCall,
      radius: 40.r,
      containedInkWell: true,
      splashColor: CraveColors.reddish_orange.withOpacity(0.3),
      child: CircleAvatar(
        backgroundColor: CraveColors.dark_red,
        radius: 32.r,
        child: Icon(
          PhosphorIcons.phoneDisconnect(PhosphorIconsStyle.fill),
          color: Colors.white,
          size: 28.sp,
        ),
      ),
    );
  }
}
