import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

import '../../features/dashboard/presentation/screens/dashboard.dart';
import '../services/navigation_service.dart';

class CraveRoundedAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  String headerText;
  String? subText;
  Widget? appBarWidget;

  CraveRoundedAppBar(this.headerText, {this.subText, this.appBarWidget});

  @override
  Size get preferredSize => Size.fromHeight(130.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //Spacer(),
                  Spacer(),
                  // Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          NavigationService().push(page: DashboardScreen.path);
                          // Navigator.of(context).pop();
                        },
                        child: Image.asset(
                          "${CraveConstants.baseImg}/app_icon_white.png",
                          width: 57.w,
                          height: 22.h,
                        ),
                      ),
                      if (appBarWidget != null)
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 17.w), // Match existing padding
                          child: Align(
                            alignment: Alignment
                                .topCenter, // Or your desired alignment
                            child: appBarWidget!,
                          ),
                        ),
                    ],
                  ),
                  //SizedBox(height: 16.h),
                  Spacer(),
                  // Title
                  Text(
                    headerText,
                    style: CraveTextStyles.headLine1(context).copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  // Subtitle
                  if (subText != null)
                    Text(
                      subText!,
                      style: CraveTextStyles.caption1(context).copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                ],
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
