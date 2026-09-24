import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_chat_field.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_user_icon.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class MatchedScreen extends StatefulWidget {
  static String path = "/matchedscreen";

  final PotentialMatch? profile;

  MatchedScreen({Key? key}) : profile = Get.arguments?['profile'], super(key: key);

  @override
  _MatchedScreenState createState() => _MatchedScreenState();
}

class _MatchedScreenState extends State<MatchedScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  ConversationController? ctrl;
  late PotentialMatch? currentProfile = widget.profile;
  final TextEditingController _chatFieldController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.profile?.profile.agoraUsername != null &&
        widget.profile!.profile.agoraUsername.trim().isNotEmpty) {
      ctrl = Get.put(
          ConversationController(channelId: widget.profile!.profile.agoraUsername));
    } else {
      _resolveAgoraUsernameAndInitCtrl();
    }
    // Initialize the animation controller
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );

    // Define the scale animation
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInExpo,
      ),
    );

    // Define the fade animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    // Start the animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _chatFieldController.dispose();
    super.dispose();
  }

  Future<void> _resolveAgoraUsernameAndInitCtrl() async {
    final userId = currentProfile?.profile.id.isNotEmpty == true
        ? currentProfile!.profile.id
        : (currentProfile?.matchUserId ?? '');
    if (userId.isEmpty) return;

    try {
      if (Get.isRegistered<MatchesService>()) {
        final matchesService = Get.find<MatchesService>();
        final res = await matchesService.getUserProfile(userId);
        if (res.isSuccess && res.data != null) {
          final agoraUsername = res.data['agoraUsername']?.toString() ?? '';
          if (agoraUsername.isNotEmpty) {
            currentProfile = currentProfile?.copyWith(
              profile: currentProfile?.profile.copyWith(agoraUsername: agoraUsername),
            );
            if (Get.isRegistered<ConversationController>()) {
              Get.delete<ConversationController>();
            }
            ctrl = Get.put(ConversationController(channelId: agoraUsername));
          }
        }
      }
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(211, 47, 47, 0.95),
                  Colors.black,
                ],
              ),
            ),
          ),
          flameBg(),
          matchInfo(),
          chatWidget()
        ],
      ),
    );
  }

  flameBg() {
    return Align(
      alignment: Alignment.center,
      child: Container(
        height: 460.h,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Image.asset(
                "${CraveConstants.baseImg}/bg_flame.png", // Replace with actual asset path
                width: 207.w,
                height: 296.h,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Image.asset(
                "${CraveConstants.baseImg}/bg_hrt.png", // Replace with actual asset path
                width: 330,
                height: 330,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chatWidget() {
    return Positioned(
      bottom: 40.h,
      left: 0,
      right: 0,
      child: MatchedChatField(
        userName: widget.profile?.profile.firstName ?? 'User',
        chatController: _chatFieldController,
        chat: (message) async {
          if (ctrl == null) {
            await _resolveAgoraUsernameAndInitCtrl();
          }
          if (ctrl != null) {
            ctrl!.sendMessage(content: message);
          } else {
            showError('Unable to start conversation: chat ID is still resolving.');
          }
        },
      ),
    );
  }

  matchInfo() {
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: Container(
                      width: 240.h,
                      height: 180.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Left Circle Image
                          Positioned(
                            left: 0,
                            child: MatchedUserIcon(
                                imgUrl: Get.isRegistered<UserData>() &&
                                        Get.find<UserData>().pictures.isNotEmpty
                                    ? Get.find<UserData>().pictures.first.url ??
                                        ''
                                    : '',
                                userName: "You"),
                          ),
                          // Right Circle Image
                          Positioned(
                            right: 0,
                            child: MatchedUserIcon(
                                imgUrl: widget.profile?.profile.pictures.isNotEmpty == true
                                    ? widget.profile!.profile.pictures.first.url ?? ''
                                    : '',
                                userName: widget.profile?.profile.firstName ?? 'User'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: Text(
                      "It's a Match!!",
                      style: CraveTextStyles.headLine1(context).copyWith(
                          fontSize: 24.sp,
                          color: CraveColors.dark_red2,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                );
              }),
          SizedBox(height: 8.h),
          Text(
            "You've found a match! Get to know ${widget.profile?.profile.firstName ?? 'them'}.",
            textAlign: TextAlign.center,
            style: CraveTextStyles.caption1(context).copyWith(
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}
