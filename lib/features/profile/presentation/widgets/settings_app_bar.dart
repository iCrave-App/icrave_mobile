import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class CraveSettingsRoundedAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  String headerText;
  String? subText;
  Widget? appBarWidget;

    CraveSettingsRoundedAppBar(this.headerText, {this.subText, this.appBarWidget});

  @override
  Size get preferredSize =>  Size.fromHeight(100.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading:  false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
    borderRadius:  BorderRadius.only(
    bottomLeft: Radius.circular(30.r),
    bottomRight: Radius.circular(30.r),
    ),
        child: Stack(
          fit: StackFit.expand,
          children: [
          /*  Image.asset(
              "${CraveConstants.baseImg}/rounded_app_bar_bg.jpeg", // Use constant for image path
              fit: BoxFit.cover,
            ),
           */
            Image.asset(
              "${CraveConstants.baseImg}/rounded_app_bar_bg.jpeg",
              fit: BoxFit.cover,
              width: double.infinity,
            ),

            // Semi-transparent Overlay (Optional: Improves text readability)
           Container(
              decoration: BoxDecoration(
                color: CraveColors.dark_red.withOpacity(0.9),
              ),
            ),

            Padding(
              padding:  EdgeInsets.symmetric( vertical: 24.w),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                
                    Text(
                      headerText,
                      style: CraveTextStyles.headLine1(context).copyWith(
                        fontSize: math.min(24.sp, 24),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: math.min(6.h, 6)),
                    // Subtitle
                    if (subText != null)
                      Text(
                        subText!,
                        style: CraveTextStyles.caption1(context).copyWith(
                          fontSize: math.min(14.sp, 14),
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            /*
            if(appBarWidget!=null)
            Positioned(
              left: 200,
              right: 0, // Changed from 20 to 0 to take full width
              top: 50,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 17.w), // Match existing padding
                child: Align(
                  alignment: Alignment.topCenter, // Or your desired alignment
                  child: appBarWidget!,
                ),
              ),
            ),

               */

          ],
        ),
      ),
    );
  }
}
