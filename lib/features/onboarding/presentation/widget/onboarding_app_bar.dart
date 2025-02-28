import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class OnboardingAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String headerText;
  final String subText;
  final bool hasBackButton;
  final double? height;

  const OnboardingAppBar({

    Key? key,
    required this.hasBackButton,
    required this.headerText,
    required this.subText,
    this.height
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: hasBackButton, // Automatically show back button if true
      leading: hasBackButton
          ? GestureDetector(
        onTap: (){
          NavigationService().pop();
        },
            child: Padding(
                    padding: EdgeInsets.only(top: 24.h, left: 8.w),
                    // const EdgeInsets.symmetric(horizontal: 18.0), // Padding for the icon
                    child:
                    SvgPicture.asset(
            "${CraveConstants.baseSvg}/arrow_left.svg",
            width: 40.w,
            height: 40.h,
                    ),
                  ),

          )
          : null,
      backgroundColor: Colors.transparent, // If you want a transparent background
      elevation: 0, // Removes shadow
     bottom: PreferredSize(
        preferredSize: preferredSize,
        child: Padding(
          padding: const EdgeInsets.only(left: 26.0,bottom: 26.0,right: 79,),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Align text to start
            children: [
              Text(
                headerText,
                style: CraveTextStyles.headLine1(context).copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                subText,
                style: CraveTextStyles.headLine1(context).copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height ?? 156.h);
}
