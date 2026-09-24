import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/gift/presentation/widgets/floating_gift_celebration.dart';
import 'package:icrave_mobile/features/gift/presentation/widgets/virtual_gift_bottom_sheet.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LiveStageBottomSheet extends StatefulWidget {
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
  State<LiveStageBottomSheet> createState() => _LiveStageBottomSheetState();
}

class _ReactionItem {
  final String id;
  final String emoji;
  final double startX;

  _ReactionItem({required this.id, required this.emoji, required this.startX});
}

class _LiveStageBottomSheetState extends State<LiveStageBottomSheet> {
  final RxList<_ReactionItem> _reactions = <_ReactionItem>[].obs;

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
      child: Stack(
        children: [
          Obx(() {
            final duration = liveCtrl.stageDuration.value;
            final durationStr =
                "${duration.inHours > 0 ? '${duration.inHours}:' : ''}${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";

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
                _buildHeaderBar(context, liveCtrl, durationStr),

                // Stage Info & Topic
                _buildStageInfo(context, liveCtrl),

                // Stage Body: Speakers & Listeners Grid
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hand Raise Requests (Host only)
                        if (liveCtrl.isHost.value && liveCtrl.handRaisesList.isNotEmpty)
                          _buildHandRaiseQueue(context, liveCtrl),

                        // Section: Speakers on Stage
                        Row(
                          children: [
                            Text(
                              "SPEAKERS ON STAGE",
                              style: CraveTextStyles.caption2(context).copyWith(
                                color: Colors.white60,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              "${liveCtrl.speakersList.length}",
                              style: TextStyle(
                                color: CraveColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),

                        // Speakers Grid
                        _buildSpeakersGrid(context, liveCtrl),

                        SizedBox(height: 24.h),

                        // Section: Listeners
                        Row(
                          children: [
                            Text(
                              "LISTENERS",
                              style: CraveTextStyles.caption2(context).copyWith(
                                color: Colors.white60,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(PhosphorIconsFill.headphones, color: Colors.white38, size: 14.sp),
                                SizedBox(width: 4.w),
                                Text(
                                  "${liveCtrl.listenersCount.value}",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),

                        // Audience Pulse Visualizer
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: Colors.white.withOpacity(0.06)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: CraveColors.primaryColor.withOpacity(0.15),
                                ),
                                child: Icon(
                                  PhosphorIconsFill.usersThree,
                                  color: CraveColors.primaryColor,
                                  size: 20.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  "${liveCtrl.listenersCount.value} cravers are tuned in. Tap any speaker to send a gift, or tap emojis to react live!",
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

                // Live Reaction Emojis Bar
                _buildReactionsBar(),

                // Bottom Action Bar
                _buildBottomControls(context, liveCtrl),
              ],
            );
          }),

          // Floating Reaction Emojis
          _buildFloatingReactionsLayer(),

          // Floating Virtual Gift Celebration Overlay
          const FloatingGiftCelebrationOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeaderBar(BuildContext context, LiveAudioController liveCtrl, String durationStr) {
    return Padding(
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
          // Minimize Button
          IconButton(
            icon: Icon(PhosphorIconsRegular.caretDown, color: Colors.white70, size: 24.sp),
            onPressed: () {
              Navigator.of(context).pop();
            },
            tooltip: "Minimize to floating bar",
          ),
        ],
      ),
    );
  }

  Widget _buildStageInfo(BuildContext context, LiveAudioController liveCtrl) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("🎙️", style: TextStyle(fontSize: 18.sp)),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  liveCtrl.activeStageTitle.value.isNotEmpty
                      ? liveCtrl.activeStageTitle.value
                      : "${liveCtrl.activeRoomName.value} Live",
                  style: CraveTextStyles.title3(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            "in ${liveCtrl.activeRoomName.value}",
            style: CraveTextStyles.caption1(context).copyWith(
              color: CraveColors.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 12.h),
          Divider(color: Colors.white12, height: 1.h),
        ],
      ),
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
        mainAxisSpacing: 14.h,
        childAspectRatio: 0.78,
      ),
      itemCount: liveCtrl.speakersList.length,
      itemBuilder: (context, index) {
        final speaker = liveCtrl.speakersList[index];
        final isSpeakerHost = speaker.role == 'host';

        return GestureDetector(
          onTap: () => _openGiftSheet(context, liveCtrl, targetUserId: speaker.userId),
          child: Column(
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
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18.sp,
                            ),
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
                )
              else
                Container(
                  margin: EdgeInsets.only(top: 2.h),
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.amber.withOpacity(0.3), width: 0.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("🎁", style: TextStyle(fontSize: 8)),
                      SizedBox(width: 2.w),
                      Text(
                        "Gift",
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 8.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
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
              Icon(PhosphorIconsFill.hand, color: Colors.amber, size: 16.sp),
              SizedBox(width: 6.w),
              Text(
                "Hand Raise Requests (${liveCtrl.handRaisesList.length})",
                style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ...liveCtrl.handRaisesList.map((hr) => Container(
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14.r,
                      backgroundImage: hr.avatar.isNotEmpty ? CachedNetworkImageProvider(hr.avatar) : null,
                      child: hr.avatar.isEmpty
                          ? Text(hr.name.isNotEmpty ? hr.name[0] : 'C', style: const TextStyle(fontSize: 10))
                          : null,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        hr.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.greenAccent, size: 22),
                      onPressed: () => liveCtrl.handleHandAction(hr.userId, 'accept'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    SizedBox(width: 8.w),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.redAccent, size: 22),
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

  Widget _buildReactionsBar() {
    final emojis = ["❤️", "🔥", "👏", "🥂", "😮", "😂"];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: emojis.map((emoji) {
          return GestureDetector(
            onTap: () => _addReaction(emoji),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              padding: EdgeInsets.all(7.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(emoji, style: TextStyle(fontSize: 18.sp)),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _addReaction(String emoji) {
    final screenW = MediaQuery.of(context).size.width;
    final randomX = (screenW * 0.2) + math.Random().nextDouble() * (screenW * 0.6);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _reactions.add(_ReactionItem(id: id, emoji: emoji, startX: randomX));
  }

  Widget _buildFloatingReactionsLayer() {
    return Obx(() {
      return Stack(
        children: _reactions.map((r) {
          return _FloatingReactionBubble(
            key: ValueKey(r.id),
            emoji: r.emoji,
            startX: r.startX,
            onComplete: () {
              _reactions.removeWhere((item) => item.id == r.id);
            },
          );
        }).toList(),
      );
    });
  }

  Widget _buildBottomControls(BuildContext context, LiveAudioController liveCtrl) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                size: 24.sp,
              ),
              onPressed: () => liveCtrl.toggleSpeakerphone(),
              tooltip: "Speaker",
            ),

            // Virtual Gift Button
            GestureDetector(
              onTap: () => _openGiftSheet(context, liveCtrl),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF2A54), Color(0xFFFF7A00)],
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF2A54).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("🎁", style: TextStyle(fontSize: 16)),
                    SizedBox(width: 4.w),
                    Text(
                      "Gift",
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

            // Mic Toggle (if on stage) OR Raise Hand (if listener)
            if (liveCtrl.isBroadcaster.value)
              GestureDetector(
                onTap: () => liveCtrl.toggleMute(),
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: liveCtrl.isMuted.value ? Colors.white12 : CraveColors.primaryColor,
                  ),
                  child: Icon(
                    liveCtrl.isMuted.value ? PhosphorIconsRegular.microphoneSlash : PhosphorIconsFill.microphone,
                    color: Colors.white,
                    size: 24.sp,
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: () => liveCtrl.raiseHand(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: liveCtrl.isHandRaised.value ? Colors.amber : CraveColors.primaryColor,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIconsFill.hand,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        liveCtrl.isHandRaised.value ? "Raised" : "Raise Hand",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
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
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsRegular.signOut,
                      color: Colors.redAccent,
                      size: 18.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      liveCtrl.isHost.value ? "End" : "Leave",
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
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

  void _openGiftSheet(BuildContext context, LiveAudioController liveCtrl, {String? targetUserId}) {
    List<GiftRecipient> recipients = [];
    for (final speaker in liveCtrl.speakersList) {
      recipients.add(GiftRecipient(
        id: speaker.userId,
        name: speaker.name,
        avatar: speaker.avatar,
        role: speaker.role == 'host' ? 'Host' : 'Speaker',
      ));
    }
    if (recipients.isEmpty) {
      recipients.add(GiftRecipient(
        id: '',
        name: liveCtrl.activeRoomName.value,
        avatar: '',
        role: 'Host',
      ));
    }

    VirtualGiftBottomSheet.show(
      context,
      recipients: recipients,
      initialRecipientId: targetUserId,
      roomId: liveCtrl.activeRoomId.value,
    );
  }
}

class _FloatingReactionBubble extends StatefulWidget {
  final String emoji;
  final double startX;
  final VoidCallback onComplete;

  const _FloatingReactionBubble({
    super.key,
    required this.emoji,
    required this.startX,
    required this.onComplete,
  });

  @override
  State<_FloatingReactionBubble> createState() => _FloatingReactionBubbleState();
}

class _FloatingReactionBubbleState extends State<_FloatingReactionBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _yAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _yAnim = Tween<double>(begin: 0, end: -350).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _fadeAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.6, 1.0, curve: Curves.easeIn)),
    );
    _scaleAnim = Tween<double>(begin: 0.6, end: 1.4).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.3, curve: Curves.elasticOut)),
    );

    _ctrl.forward().then((_) {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Positioned(
          bottom: 120.h - _yAnim.value,
          left: widget.startX,
          child: Opacity(
            opacity: _fadeAnim.value.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: _scaleAnim.value,
              child: Text(widget.emoji, style: const TextStyle(fontSize: 28)),
            ),
          ),
        );
      },
    );
  }
}
