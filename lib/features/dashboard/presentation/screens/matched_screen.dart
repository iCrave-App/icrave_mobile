import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_chat_field.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/matched_user_icon.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';


class MatchedScreen extends StatefulWidget {
  static String path = "/matchedscreen";

  @override
  _MatchedScreenState createState() => _MatchedScreenState();
}

class _MatchedScreenState extends State<MatchedScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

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
      body:
      Stack(

        children: [

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.orange.withOpacity(0.95),
                  Colors.green.withOpacity(0.95),
                ],
              ),
            ),
          ),
          Align(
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
          ),
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 240.h,
                  height: 180.h,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Left Circle Image
                      Positioned(
                        left: 0, // Adjust the horizontal position
                        child: MatchedUserIcon(
                            imgUrl: "/profile1.jpeg", userName: "You"),
                      ),
                      // Right Circle Image
                      Positioned(
                        right: 0, // Adjust the horizontal position
                        child: MatchedUserIcon(
                            imgUrl: "/profile2.jpeg", userName: "Charlie"),
                      ),
                    ],
                  ),
                ),
                // Match Text
                Text("It's a Match!!",
                    style: CraveTextStyles.headLine1(context).copyWith(
                        fontSize: 24.sp,
                        color: CraveColors.dark_red2,
                        fontWeight: FontWeight.w700)
                ),
                SizedBox(height: 8),
                Text(
                  "You've found a match! Get to know Charlie.",
                  textAlign: TextAlign.center,
                  style: CraveTextStyles.caption1(context).copyWith(
                    fontSize: 10.sp,
                  ),
                ),

              ],
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Column(
              children: [
                Expanded(
                  flex:5,
                    child: SizedBox(height: 0.h,)),
                Expanded(
                  flex: 1,
                  child: MatchedChatField(
                    userName: "Charlie",
                    chat: (message) {
                      print("Message sent: $message");
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



