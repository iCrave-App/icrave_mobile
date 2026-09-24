import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/speed_date_roulette_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SpeedDateRouletteScreen extends StatefulWidget {
  static const String path = "/speedDateRouletteScreen";

  const SpeedDateRouletteScreen({super.key});

  @override
  State<SpeedDateRouletteScreen> createState() => _SpeedDateRouletteScreenState();
}

class _SpeedDateRouletteScreenState extends State<SpeedDateRouletteScreen>
    with TickerProviderStateMixin {
  late final SpeedDateRouletteController controller;
  late AnimationController _radarController;
  late AnimationController _soundWaveController;

  @override
  void initState() {
    super.initState();
    controller = Get.put(SpeedDateRouletteController());
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _soundWaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    controller.startQueue();
  }

  @override
  void dispose() {
    _radarController.dispose();
    _soundWaveController.dispose();
    super.dispose();
  }

  String _formatTimer(int totalSecs) {
    final mins = totalSecs ~/ 60;
    final secs = totalSecs % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _confirmLeave(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F080D),
        body: SafeArea(
          child: Obx(() {
            switch (controller.state.value) {
              case SpeedDateState.queueing:
                return _buildQueueingView(context);
              case SpeedDateState.timeout:
                return _buildTimeoutView(context);
              case SpeedDateState.matched:
                return _buildAudioCallView(context);
              case SpeedDateState.mutualReveal:
                return _buildMutualRevealView(context);
              case SpeedDateState.idle:
              case SpeedDateState.callEnded:
              default:
                return _buildEndedView(context);
            }
          }),
        ),
      ),
    );
  }

  void _confirmLeave(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1218),
        title: const Text("Leave Blind Date?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure you want to end this 3-minute blind date session?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Stay"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.endCall();
              Get.back();
            },
            child: Text("Leave", style: TextStyle(color: CraveColors.dark_red)),
          ),
        ],
      ),
    );
  }

  // ================= 1. QUEUEING STATE =================
  Widget _buildQueueingView(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Craving Hour Live / Rush Status Card
          Obx(() {
            final isRush = controller.isRushActive.value;
            final queueCount = controller.activeQueueCount.value;

            return Container(
              margin: EdgeInsets.only(top: 8.h, bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isRush
                      ? [const Color(0xFF3B0B1D), const Color(0xFF1F060F)]
                      : [const Color(0xFF1E1520), const Color(0xFF120C14)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isRush
                      ? const Color(0xFFFF2A54)
                      : const Color(0xFFFF2A54).withOpacity(0.3),
                  width: 1.2,
                ),
                boxShadow: isRush
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFF2A54).withOpacity(0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: isRush
                          ? const Color(0xFFFF2A54).withOpacity(0.2)
                          : Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isRush ? PhosphorIconsFill.fire : PhosphorIconsFill.clockCountdown,
                      color: isRush ? const Color(0xFFFF2A54) : Colors.amberAccent,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isRush ? "🔥 CRAVING HOUR IS LIVE" : "⚡ CRAVING HOUR",
                              style: TextStyle(
                                color: isRush ? const Color(0xFFFF2A54) : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Spacer(),
                            if (isRush)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF2A54),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  "2X SPEED",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          isRush
                              ? "$queueCount cravers online • Instant audio pairing active"
                              : (controller.rushDescription.value.isNotEmpty
                                  ? controller.rushDescription.value
                                  : "Peak queue hours with 2x match speed"),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const Spacer(),
          // Radar Pulse Animation
          AnimatedBuilder(
            animation: _radarController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  for (int i = 1; i <= 3; i++)
                    Container(
                      width: (120.w + (i * 50.w) * _radarController.value).clamp(0, 300),
                      height: (120.w + (i * 50.w) * _radarController.value).clamp(0, 300),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: CraveColors.primaryColor.withOpacity(
                            (1.0 - _radarController.value).clamp(0.0, 1.0) / i,
                          ),
                          width: 2,
                        ),
                      ),
                    ),
                  Container(
                    width: 110.w,
                    height: 110.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [CraveColors.primaryColor, CraveColors.dark_red],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: CraveColors.primaryColor.withOpacity(0.5),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(PhosphorIconsFill.lightning, color: Colors.white, size: 44.sp),
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 48.h),

          Text(
            "⚡ 3-Minute Blind Date",
            style: CraveTextStyles.title1(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Obx(
            () => Text(
              "Searching active cravers... (${controller.searchRemainingSeconds.value}s left)",
              style: CraveTextStyles.body3(context).copyWith(
                color: Colors.white70,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(),

          // Cancel Button
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton(
              onPressed: () {
                controller.cancelQueue();
                Get.back();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              child: const Text("Cancel Queue", style: TextStyle(color: Colors.white70)),
            ),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  // ================= TIMEOUT STATE =================
  Widget _buildTimeoutView(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CraveColors.primaryColor.withOpacity(0.12),
              border: Border.all(color: CraveColors.primaryColor.withOpacity(0.4), width: 1.5),
            ),
            child: Center(
              child: Text("🧭", style: TextStyle(fontSize: 44.sp)),
            ),
          ),
          SizedBox(height: 28.h),
          Text(
            "No Active Matches Found",
            style: CraveTextStyles.title1(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            "We searched for active singles looking for quick 3-minute voice dates, but none are available right this moment.\n\nYou can try searching again or submit your Classic Blind Date Form to get paired asynchronously!",
            style: CraveTextStyles.body3(context).copyWith(
              color: Colors.white70,
              height: 1.4,
              fontSize: 13.sp,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          CraveButton(
            onPressed: () {
              controller.startQueue();
            },
            text: "Try Searching Again",
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            height: 48.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Colors.white38, width: 1.2),
              color: Colors.white.withOpacity(0.08),
            ),
            child: TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () async {
                Get.back();
                final blindCtrl = Get.find<BlindDateController>();
                final user = Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty();
                await blindCtrl.gotoBlindDateForm(user);
              },
              child: Text(
                "Use Classic Blind Date Form",
                style: CraveTextStyles.body2(context).copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Go Back", style: TextStyle(color: Colors.white54)),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  // ================= 2. ACTIVE 3-MINUTE AUDIO CALL =================
  Widget _buildAudioCallView(BuildContext context) {
    final secs = controller.remainingSeconds.value;
    final partner = controller.partner.value;
    final isWarning = secs <= 30;

    return Column(
      children: [
        // Top Timer Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(PhosphorIconsFill.shieldCheck, color: Colors.white70, size: 14.sp),
                    SizedBox(width: 4.w),
                    Text(
                      "Anonymous Voice",
                      style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

              // Circular Countdown Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isWarning ? Colors.red.withOpacity(0.25) : CraveColors.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isWarning ? Colors.redAccent : CraveColors.primaryColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsFill.timer,
                      color: isWarning ? Colors.redAccent : CraveColors.primaryColor,
                      size: 16.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      _formatTimer(secs),
                      style: TextStyle(
                        color: isWarning ? Colors.redAccent : Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Blurred Avatar Area
        Expanded(
          flex: 4,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Dynamic Live Audio Volume Visualizer (Concentric Rings & Glow)
                Obx(() {
                  final partnerVol = controller.partnerVolumeLevel.value;
                  final isPartnerSpeaking = partnerVol > 0.05;

                  return AnimatedBuilder(
                    animation: _soundWaveController,
                    builder: (context, child) {
                      final idlePulse = _soundWaveController.value;

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow ripple when partner speaks
                          if (isPartnerSpeaking)
                            Container(
                              width: (180.w * (1.0 + partnerVol * 0.35)).clamp(150.0, 240.0),
                              height: (180.w * (1.0 + partnerVol * 0.35)).clamp(150.0, 240.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: CraveColors.primaryColor.withOpacity((partnerVol * 0.65).clamp(0.1, 0.85)),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: CraveColors.primaryColor.withOpacity((partnerVol * 0.5).clamp(0.15, 0.7)),
                                    blurRadius: 32,
                                    spreadRadius: partnerVol * 8,
                                  ),
                                ],
                              ),
                            ),

                          // Inner reactive ring
                          Container(
                            padding: EdgeInsets.all(isPartnerSpeaking ? (12.w * partnerVol + 5.w) : (6.w * idlePulse + 4.w)),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isPartnerSpeaking
                                    ? CraveColors.primaryColor.withOpacity(0.95)
                                    : CraveColors.primaryColor.withOpacity(0.35 * idlePulse + 0.2),
                                width: isPartnerSpeaking ? 3.5 : 2.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(80.r),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Partner Avatar or Placeholder
                                  Container(
                                    width: 140.w,
                                    height: 140.w,
                                    color: const Color(0xFF26121E),
                                    child: (partner?.avatar.isNotEmpty == true)
                                        ? CachedNetworkImage(
                                            imageUrl: partner!.avatar,
                                            fit: BoxFit.cover,
                                          )
                                        : Icon(PhosphorIconsFill.user, color: Colors.white30, size: 64.sp),
                                  ),
                                  // Frosted Glass Blur Mask
                                  BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                    child: Container(
                                      width: 140.w,
                                      height: 140.w,
                                      color: Colors.black.withOpacity(0.35),
                                    ),
                                  ),
                                  // Mystery Sparkle Icon
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(PhosphorIconsFill.sparkle, color: CraveColors.primaryColor, size: 36.sp),
                                      SizedBox(height: 4.h),
                                      Text(
                                        "Secret Craver",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                }),

                // Live Audio Equalizer Indicator
                SizedBox(height: 10.h),
                Obx(() {
                  final partnerVol = controller.partnerVolumeLevel.value;
                  final isPartnerSpeaking = partnerVol > 0.05;

                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: isPartnerSpeaking
                          ? CraveColors.primaryColor.withOpacity(0.18)
                          : Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isPartnerSpeaking
                            ? CraveColors.primaryColor.withOpacity(0.55)
                            : Colors.white12,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsFill.waveform,
                          color: isPartnerSpeaking ? CraveColors.primaryColor : Colors.white38,
                          size: 14.sp,
                        ),
                        SizedBox(width: 6.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(7, (i) {
                            final barHeight = isPartnerSpeaking
                                ? (6.0 + (i % 3 + 1) * (partnerVol * 14.0)).clamp(4.0, 20.0)
                                : 4.0;
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
                              width: 3.w,
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: isPartnerSpeaking ? CraveColors.primaryColor : Colors.white30,
                                borderRadius: BorderRadius.circular(2.r),
                              ),
                            );
                          }),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          isPartnerSpeaking ? "Speaking..." : "Listening",
                          style: TextStyle(
                            color: isPartnerSpeaking ? Colors.white : Colors.white54,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: 14.h),
                Text(
                  partner?.firstName ?? "Anonymous Craver",
                  style: CraveTextStyles.title2(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "Photos unlock at 0:00 if both crave more! 🔥",
                  style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                ),
              ],
            ),
          ),
        ),

        // Synchronized Icebreaker Question Card
        Expanded(
          flex: 3,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Obx(() {
              final icebreakers = controller.icebreakers;
              final idx = controller.currentIcebreakerIndex.value;
              final question = icebreakers.isNotEmpty ? icebreakers[idx] : "What is your biggest spontaneous dream?";

              return Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2E1321),
                      const Color(0xFF1B0C15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: CraveColors.primaryColor.withOpacity(0.35)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text("💡", style: TextStyle(fontSize: 14.sp)),
                            SizedBox(width: 6.w),
                            Text(
                              "ICEBREAKER #${idx + 1}",
                              style: TextStyle(
                                color: CraveColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.sp,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => controller.nextIcebreaker(),
                          child: Row(
                            children: [
                              Text(
                                "Next Question",
                                style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w600),
                              ),
                              Icon(PhosphorIconsRegular.caretRight, color: Colors.white70, size: 14.sp),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Text(
                        "\"$question\"",
                        style: CraveTextStyles.body2(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Text(
                      "Take turns answering aloud on mic!",
                      style: TextStyle(color: Colors.white38, fontSize: 10.sp),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),

        // Decision Prompt OR Call Controls
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: const Color(0xFF180D14),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // "Do you crave more?" Decision Card (visible when time is running out or user triggers)
              if (secs <= 45 || controller.hasSubmittedDecision.value)
                Padding(
                  padding: EdgeInsets.only(bottom: 14.h),
                  child: Column(
                    children: [
                      Text(
                        "Do you crave more?",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.sp),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "If you both tap Yes, full photos and chat unlock!",
                        style: TextStyle(color: Colors.white60, fontSize: 11.sp),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: controller.hasSubmittedDecision.value
                                  ? null
                                  : () => controller.submitDecision(false),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white24),
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                              ),
                              child: const Text("Pass 👋", style: TextStyle(color: Colors.white70)),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: controller.hasSubmittedDecision.value
                                  ? null
                                  : () => controller.submitDecision(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CraveColors.primaryColor,
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                              ),
                              child: Text(
                                controller.hasSubmittedDecision.value ? "Choice Saved ✔" : "Yes, I Crave More! 🔥",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Audio Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Speaker
                  IconButton(
                    icon: Icon(
                      controller.isSpeakerphone.value ? PhosphorIconsFill.speakerHigh : PhosphorIconsRegular.speakerNone,
                      color: controller.isSpeakerphone.value ? CraveColors.primaryColor : Colors.white60,
                      size: 26.sp,
                    ),
                    onPressed: () => controller.toggleSpeaker(),
                  ),

                  // Mic Mute with Live Decibel Indicator
                  Obx(() {
                    final localVol = controller.localVolumeLevel.value;
                    final isSpeaking = localVol > 0.05 && !controller.isMuted.value;

                    return GestureDetector(
                      onTap: () => controller.toggleMute(),
                      child: Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.isMuted.value
                              ? Colors.white12
                              : CraveColors.primaryColor,
                          boxShadow: isSpeaking
                              ? [
                                  BoxShadow(
                                    color: Colors.greenAccent.withOpacity((localVol * 0.85).clamp(0.3, 0.9)),
                                    blurRadius: 20,
                                    spreadRadius: (localVol * 6).clamp(2.0, 8.0),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          controller.isMuted.value
                              ? PhosphorIconsRegular.microphoneSlash
                              : PhosphorIconsFill.microphone,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                      ),
                    );
                  }),

                  // End Call
                  IconButton(
                    icon: Icon(PhosphorIconsRegular.phoneDisconnect, color: Colors.redAccent, size: 26.sp),
                    onPressed: () => _confirmLeave(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= 3. MUTUAL REVEAL UNBLUR CELEBRATION =================
  Widget _buildMutualRevealView(BuildContext context) {
    final partner = controller.partner.value;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Text("🎉", style: TextStyle(fontSize: 44.sp)),
          SizedBox(height: 10.h),
          Text(
            "It's a Mutual Crave!",
            style: CraveTextStyles.title1(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            "You both clicked 'Yes'! Your profiles are unlocked.",
            style: TextStyle(color: Colors.white70, fontSize: 13.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 28.h),

          // Unblurred Full Partner Avatar
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CraveColors.primaryColor, width: 3),
              boxShadow: [
                BoxShadow(
                  color: CraveColors.primaryColor.withOpacity(0.5),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 64.r,
              backgroundColor: const Color(0xFF2A1420),
              backgroundImage: (partner?.avatar.isNotEmpty == true)
                  ? CachedNetworkImageProvider(partner!.avatar)
                  : null,
              child: (partner?.avatar.isEmpty ?? true)
                  ? Text(partner?.firstName.isNotEmpty == true ? partner!.firstName[0] : 'C',
                      style: TextStyle(color: Colors.white, fontSize: 32.sp, fontWeight: FontWeight.bold))
                  : null,
            ),
          ),

          SizedBox(height: 16.h),
          Text(
            "${partner?.firstName ?? 'Craver'}, ${partner?.age ?? 25}",
            style: CraveTextStyles.title2(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
            ),
          ),
          if (partner?.bio.isNotEmpty == true) ...[
            SizedBox(height: 6.h),
            Text(
              "\"${partner!.bio}\"",
              style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic, fontSize: 12.sp),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const Spacer(),

          // Start Chatting Button
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: () => controller.startDirectChat(),
              style: ElevatedButton.styleFrom(
                backgroundColor: CraveColors.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(PhosphorIconsFill.chatCircleText, color: Colors.white, size: 20.sp),
                  SizedBox(width: 8.w),
                  const Text("Start Chatting Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),

          TextButton(
            onPressed: () {
              controller.endCall();
              Get.back();
            },
            child: const Text("Back to Blind Dates", style: TextStyle(color: Colors.white60)),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  // ================= 4. ENDED STATE =================
  Widget _buildEndedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(PhosphorIconsRegular.phoneSlash, color: Colors.white38, size: 54.sp),
            SizedBox(height: 18.h),
            Text(
              "Blind Date Ended",
              style: CraveTextStyles.title2(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Ready to try your luck with another connection?",
              style: TextStyle(color: Colors.white60, fontSize: 13.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28.h),
            ElevatedButton(
              onPressed: () => controller.startQueue(),
              style: ElevatedButton.styleFrom(
                backgroundColor: CraveColors.primaryColor,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              ),
              child: const Text("Queue Again ⚡", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => Get.back(),
              child: const Text("Go to Explore", style: TextStyle(color: Colors.white60)),
            ),
          ],
        ),
      ),
    );
  }
}
