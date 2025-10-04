import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class ExploreCard extends StatelessWidget {
  String title;
  int cravers;
  VoidCallback onTap;
  String asset;

  double width;
  double height;


  ExploreCard(
      {
        required this.title,
      required this.cravers,
      required this.asset,
      required this.onTap,
      required this.width,
      required this.height,
      super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 166.h,
        padding: const EdgeInsets.only(top: 18.0, left: 18.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: CraveColors.dark_red.withOpacity(0.2),
              offset: const Offset(0, 4),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        ),
        child: Stack(
          children: [
            Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: CraveTextStyles.caption1(context)
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 14.sp),
              ),
              SizedBox(
                height: 6.h,
              ),
              Row(
                children: [
                  SvgPicture.asset(
                    "${CraveConstants.baseSvg}/users.svg",
                    width: 16.w,
                    height: 16.h,
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Text(
                    "$cravers Cravers",
                    style: CraveTextStyles.caption1(context).copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: Image.asset(
                asset,
                  width: width,  // Make sure width is constrained here
                  height: height, // Same for height
                fit: BoxFit.cover, // This should prevent overflow
              ),
            ),
        ]
        ),
      ),
    );

  }
}
