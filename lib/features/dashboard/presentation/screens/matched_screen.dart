import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_chat_field.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_user_icon.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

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
  late ConversationController ctrl;




  @override
  void initState() {
    super.initState();
    if (widget.profile?.profile.agoraUsername != null) {
      ctrl = Get.put(
        ConversationController(channelId: widget.profile!.profile.agoraUsername));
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.green.withOpacity(0.95),
                  Colors.black.withOpacity(0.95),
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

  chatWidget() {
    return Align(
      alignment: Alignment.center,
      child: Column(
        children: [
          Expanded(
              flex: 5,
              child: SizedBox(
                height: 0.h,
              )),
          Expanded(
            flex: 1,
            child: MatchedChatField(
              userName: widget.profile?.profile.firstName ?? 'User',
              chat: (message) {
                ctrl.sendMessage(content: message);
              },
            ),
          ),
        ],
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
