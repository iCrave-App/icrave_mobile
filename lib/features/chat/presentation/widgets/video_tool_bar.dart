import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/chat/presentation/anim/pulse_anim.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VideoToolBar extends StatefulWidget {
  bool isMuted;
  bool isSpeaker;
  VoidCallback onMute;
  VoidCallback onSwitchCamera;
  VoidCallback onToggleCamera;
  VoidCallback onSpeaker;
  VoidCallback onEndCall;

  VideoToolBar(
      {super.key,
        required this.isMuted,
        required this.isSpeaker,
        required this.onSwitchCamera,
        required this.onToggleCamera,
        required this.onMute,
        required this.onSpeaker,
        required this.onEndCall});

  @override
  State<VideoToolBar> createState() => _AudioToolBarState();
}

class _AudioToolBarState extends State<VideoToolBar> {
  @override
  Widget build(BuildContext context) {
    return Container(

      //    decoration: BoxDecoration(borderRadius: BorderRadius.all(),),
      child: Stack(
        children: [
          Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Container(
                height: 44.h,
                width: 306.w,
                padding: EdgeInsets.only(left: 50.w, right: 16.w), // Add horizontal padding
                decoration: BoxDecoration(
                  color: CraveColors.white.withOpacity(0.9), // Slightly transparent background
                  borderRadius: BorderRadius.all(Radius.circular(10.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: Icon(
                        PhosphorIcons.headphones(PhosphorIconsStyle.light),
                        color: CraveColors.dark_red,
                      ),
                    ),

                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: Icon(
                            PhosphorIcons.microphone(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red,
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(
                            PhosphorIcons.cameraRotate(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red,
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(
                            PhosphorIcons.cameraSlash(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red,
                          ),
                        )
                      ],
                    ),

                  ],
                ),
              )
          ),
          Positioned(
            bottom: 25.h, // Adjust position as needed
            left: 0,
            right: 0,
            child: _endCallWidget(widget.onEndCall), // Your custom end call widget
          ),
        ],
      ),
    );
  }


  _endCallWidget(onEnd){
    return   InkResponse(
      onTap: onEnd,
      splashColor: CraveColors.reddish_orange.withOpacity(0.3),
      borderRadius: BorderRadius.circular(124),
      child: CircleAvatar(
        backgroundColor: CraveColors.dark_red,
        radius: 32.r,
        child: Icon(
          PhosphorIcons.phone(PhosphorIconsStyle.regular),
          color: Colors.white,
        ),
      ),
    );
  }
}
