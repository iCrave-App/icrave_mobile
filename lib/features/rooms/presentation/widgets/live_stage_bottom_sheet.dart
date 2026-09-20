import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LiveStageBottomSheet extends StatelessWidget {
  const LiveStageBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LiveStageBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LiveAudioController>()) {
      return const SizedBox.shrink();
    }

    final liveCtrl = Get.find<LiveAudioController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: const Color(0xFF140D11),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
        border: Border.all(
          color: CraveColors.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Obx(() {
        final duration = liveCtrl.stageDuration.value;
        final durationStr = "${duration.inHours > 0 ? '${duration.inHours}:' : ''}${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";

        return Column(
          children: [
            // Drag handle
            Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            // Header Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: CraveColors.dark_red,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          "LIVE",
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    durationStr,
                    style: CraveTextStyles.caption2(context).copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(PhosphorIconsRegular.caretDown, color: Colors.white70, size: 24.sp),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: "Minimize",
                  ),
                ],
              ),
            ),

            // Room Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  liveCtrl.activeStageTitle.value.isNotEmpty
                      ? liveCtrl.activeStageTitle.value
                      : liveCtrl.activeRoomName.value,
                  style: CraveTextStyles.title2(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Stage Main Content (Speakers Grid & Hand Raises)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Host Hand Raise Alert (if Host)
                    if (liveCtrl.isHost.value && liveCtrl.handRaisesList.isNotEmpty)
                      _buildHandRaiseQueue(context, liveCtrl),

                    // Stage Header
                    Row(
                      children: [
                        Icon(PhosphorIconsFill.microphone, color: CraveColors.primaryColor, size: 16.sp),
                        SizedBox(width: 6.w),
                        Text(
                          "ON STAGE (${liveCtrl.speakersList.length})",
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // Speakers Grid
                    _buildSpeakersGrid(context, liveCtrl),

                    SizedBox(height: 28.h),

                    // Listeners Section
                    Row(
                      children: [
                        Icon(PhosphorIconsFill.users, color: Colors.white60, size: 16.sp),
                        SizedBox(width: 6.w),
                        Text(
                          "LISTENERS (${liveCtrl.listenersCount.value})",
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white60,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Ambient Listener Indicator
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Icon(PhosphorIconsRegular.headphones, color: CraveColors.pinkColor, size: 22.sp),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "Enjoying the conversation? Tap 'Raise Hand' below to join the mic and share your thoughts!",
                              style: CraveTextStyles.caption2(context).copyWith(
                                color: Colors.white70,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            _buildBottomControls(context, liveCtrl),
          ],
        );
      }),
    );
  }

  Widget _buildSpeakersGrid(BuildContext context, LiveAudioController liveCtrl) {
    if (liveCtrl.speakersList.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            "No speakers on stage",
            style: CraveTextStyles.caption2(context).copyWith(color: Colors.white38),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 14.w,
        mainAxisSpacing: 18.h,
        childAspectRatio: 0.82,
      ),
      itemCount: liveCtrl.speakersList.length,
      itemBuilder: (context, index) {
        final speaker = liveCtrl.speakersList[index];
        final isSpeakerHost = speaker.role == 'host';

        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Glowing speaking ring
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: speaker.isMuted
                          ? Colors.transparent
                          : CraveColors.primaryColor.withOpacity(0.8),
                      width: 2.5,
                    ),
                  ),
                ),
                // Avatar
                CircleAvatar(
                  radius: 30.r,
                  backgroundColor: const Color(0xFF2A1620),
                  backgroundImage: speaker.avatar.isNotEmpty
                      ? CachedNetworkImageProvider(speaker.avatar)
                      : null,
                  child: speaker.avatar.isEmpty
                      ? Text(
                          speaker.name.isNotEmpty ? speaker.name[0].toUpperCase() : 'S',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18.sp),
                        )
                      : null,
                ),
                // Host badge / Mic status
                Positioned(
                  bottom: 0,
                  right: 4.w,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: speaker.isMuted ? Colors.grey.shade800 : CraveColors.primaryColor,
                      border: Border.all(color: const Color(0xFF140D11), width: 2),
                    ),
                    child: Icon(
                      speaker.isMuted ? PhosphorIconsRegular.microphoneSlash : PhosphorIconsFill.microphone,
                      color: Colors.white,
                      size: 11.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(
              speaker.name,
              style: CraveTextStyles.caption2(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (isSpeakerHost)
              Container(
                margin: EdgeInsets.only(top: 2.h),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: CraveColors.primaryColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  "HOST",
                  style: TextStyle(
                    color: CraveColors.primaryColor,
                    fontSize: 8.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHandRaiseQueue(BuildContext context, LiveAudioController liveCtrl) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsFill.hand, color: Colors.amber, size: 18.sp),
              SizedBox(width: 8.w),
              Text(
                "Hand Raise Requests (${liveCtrl.handRaisesList.length})",
                style: CraveTextStyles.body3(context).copyWith(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ...liveCtrl.handRaisesList.map((hr) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14.r,
                      backgroundImage: hr.avatar.isNotEmpty
                          ? CachedNetworkImageProvider(hr.avatar)
                          : null,
                      child: hr.avatar.isEmpty
                          ? Text(hr.name.isNotEmpty ? hr.name[0] : 'C')
                          : null,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        hr.name,
                        style: CraveTextStyles.body3(context).copyWith(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () => liveCtrl.handleHandAction(hr.userId, 'accept'),
                      style: TextButton.styleFrom(
                        backgroundColor: CraveColors.primaryColor,
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text("Bring Up", style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(width: 6.w),
                    IconButton(
                      icon: Icon(PhosphorIconsRegular.x, color: Colors.white60, size: 16.sp),
                      onPressed: () => liveCtrl.handleHandAction(hr.userId, 'reject'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBottomControls(BuildContext context, LiveAudioController liveCtrl) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1418),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: Colors.white10),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Speakerphone Toggle
            IconButton(
              icon: Icon(
                liveCtrl.isSpeakerphoneOn.value ? PhosphorIconsFill.speakerHigh : PhosphorIconsRegular.speakerNone,
                color: liveCtrl.isSpeakerphoneOn.value ? CraveColors.primaryColor : Colors.white60,
                size: 26.sp,
              ),
              onPressed: () => liveCtrl.toggleSpeakerphone(),
              tooltip: "Speaker",
            ),

            // Mic Toggle (if on stage) OR Raise Hand (if listener)
            if (liveCtrl.isBroadcaster.value)
              GestureDetector(
                onTap: () => liveCtrl.toggleMute(),
                child: Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: liveCtrl.isMuted.value ? Colors.white12 : CraveColors.primaryColor,
                  ),
                  child: Icon(
                    liveCtrl.isMuted.value ? PhosphorIconsRegular.microphoneSlash : PhosphorIconsFill.microphone,
                    color: Colors.white,
                    size: 26.sp,
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: () => liveCtrl.raiseHand(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: liveCtrl.isHandRaised.value ? Colors.amber : CraveColors.primaryColor,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIconsFill.hand,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        liveCtrl.isHandRaised.value ? "Hand Raised" : "Raise Hand",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Leave Stage OR End Stage (Host)
            GestureDetector(
              onTap: () {
                if (liveCtrl.isHost.value) {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1418),
                      title: const Text("End Live Stage?", style: TextStyle(color: Colors.white)),
                      content: const Text(
                        "Ending the live stage will close the audio broadcast for all participants.",
                        style: TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pop();
                            liveCtrl.endLiveStage();
                          },
                          child: Text("End Broadcast", style: TextStyle(color: CraveColors.dark_red)),
                        ),
                      ],
                    ),
                  );
                } else {
                  Navigator.of(context).pop();
                  liveCtrl.leaveLiveStage();
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsRegular.signOut,
                      color: Colors.redAccent,
                      size: 20.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      liveCtrl.isHost.value ? "End" : "Leave",
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
