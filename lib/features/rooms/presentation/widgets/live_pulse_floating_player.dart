import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/live_stage_bottom_sheet.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LivePulseFloatingPlayer extends StatefulWidget {
  const LivePulseFloatingPlayer({super.key});

  @override
  State<LivePulseFloatingPlayer> createState() => _LivePulseFloatingPlayerState();
}

class _LivePulseFloatingPlayerState extends State<LivePulseFloatingPlayer>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LiveAudioController>()) {
      return const SizedBox.shrink();
    }

    final liveCtrl = Get.find<LiveAudioController>();

    return Obx(() {
      // 1. If currently connected to a live stage
      if (liveCtrl.isLiveActive.value) {
        return _buildActiveStagePlayer(liveCtrl);
      }

      // 2. If not connected, but there are active broadcasts in rooms -> Show Global Live Pulse
      if (liveCtrl.appWideActiveStages.isNotEmpty) {
        return _buildGlobalPulseBanner(liveCtrl);
      }

      return const SizedBox.shrink();
    });
  }

  /// When user is listening/speaking in a live room
  Widget _buildActiveStagePlayer(LiveAudioController liveCtrl) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1418),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: CraveColors.primaryColor.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: CraveColors.primaryColor.withOpacity(0.3),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated Equalizer / Mic Wave
          AnimatedBuilder(
            animation: _glowAnimation,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CraveColors.primaryColor.withOpacity(0.2 * _glowAnimation.value + 0.1),
                  border: Border.all(
                    color: CraveColors.primaryColor.withOpacity(_glowAnimation.value),
                    width: 2,
                  ),
                ),
                child: Icon(
                  liveCtrl.isBroadcaster.value
                      ? (liveCtrl.isMuted.value ? PhosphorIconsRegular.microphoneSlash : PhosphorIconsFill.microphone)
                      : PhosphorIconsFill.broadcast,
                  color: CraveColors.primaryColor,
                  size: 18.sp,
                ),
              );
            },
          ),
          SizedBox(width: 10.w),

          // Room & Stage Info (Tap to maximize)
          Expanded(
            child: GestureDetector(
              onTap: () => LiveStageBottomSheet.show(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
                        decoration: BoxDecoration(
                          color: CraveColors.dark_red,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              liveCtrl.isBroadcaster.value ? "ON STAGE" : "LISTENING",
                              style: CraveTextStyles.caption2(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 9.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        "👥 ${liveCtrl.listenersCount.value}",
                        style: CraveTextStyles.caption2(context).copyWith(
                          color: Colors.white70,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    liveCtrl.activeStageTitle.value.isNotEmpty
                        ? liveCtrl.activeStageTitle.value
                        : liveCtrl.activeRoomName.value,
                    style: CraveTextStyles.body3(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          // Controls
          if (liveCtrl.isBroadcaster.value)
            IconButton(
              icon: Icon(
                liveCtrl.isMuted.value ? PhosphorIconsRegular.microphoneSlash : PhosphorIconsFill.microphone,
                color: liveCtrl.isMuted.value ? Colors.white60 : CraveColors.primaryColor,
                size: 20.sp,
              ),
              onPressed: () => liveCtrl.toggleMute(),
              tooltip: liveCtrl.isMuted.value ? "Unmute" : "Mute",
            )
          else
            IconButton(
              icon: Icon(
                liveCtrl.isHandRaised.value ? PhosphorIconsFill.hand : PhosphorIconsRegular.hand,
                color: liveCtrl.isHandRaised.value ? Colors.amber : Colors.white70,
                size: 20.sp,
              ),
              onPressed: () => liveCtrl.raiseHand(),
              tooltip: "Raise Hand",
            ),

          IconButton(
            icon: Icon(PhosphorIconsRegular.cornersOut, color: Colors.white70, size: 20.sp),
            onPressed: () => LiveStageBottomSheet.show(context),
            tooltip: "Expand Stage",
          ),

          IconButton(
            icon: Icon(PhosphorIconsRegular.xCircle, color: Colors.white54, size: 20.sp),
            onPressed: () => liveCtrl.leaveLiveStage(),
            tooltip: "Leave Stage",
          ),
        ],
      ),
    );
  }

  /// Global App-Wide Live Pulse (when other rooms are broadcasting)
  Widget _buildGlobalPulseBanner(LiveAudioController liveCtrl) {
    final stage = liveCtrl.appWideActiveStages.first;

    return GestureDetector(
      onTap: () async {
        final ok = await liveCtrl.joinLiveStage(stage.roomId, stage.roomName);
        if (ok && mounted) {
          LiveStageBottomSheet.show(context);
        }
      },
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF330E1B),
                  const Color(0xFF1E0E25),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: CraveColors.primaryColor.withOpacity(_glowAnimation.value * 0.8),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: CraveColors.primaryColor.withOpacity(0.3 * _glowAnimation.value),
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Glowing Fire/Live Icon
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CraveColors.primaryColor.withOpacity(0.25),
                  ),
                  child: Text("🔥", style: TextStyle(fontSize: 16.sp)),
                ),
                SizedBox(width: 10.w),

                // Live Pulse Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            "LIVE AUDIO STAGE",
                            style: CraveTextStyles.caption2(context).copyWith(
                              color: CraveColors.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 9.sp,
                              letterSpacing: 0.8,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            "•  ${stage.listenersCount} listening",
                            style: CraveTextStyles.caption2(context).copyWith(
                              color: Colors.white70,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        "${stage.roomName} — Tap to Join & Listen",
                        style: CraveTextStyles.body3(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: CraveColors.primaryColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    "Join",
                    style: CraveTextStyles.caption2(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
