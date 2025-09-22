import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class LoginOptionButton extends StatelessWidget {
 String assetName;
 VoidCallback action;
 String name;




 LoginOptionButton({required this.name,required this.assetName, required this.action});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400.w,
      height: 40.h,
      child: ElevatedButton.icon(
        onPressed: action,
        icon: SvgPicture.asset(
         assetName, // Add your Google icon asset
          height: 24,
          width: 24,
        ),
        label: Text(name),
        style: ElevatedButton.styleFrom(
          backgroundColor: CraveColors.white,
         foregroundColor: CraveColors.login_text_color,
          textStyle: TextStyle(fontSize: 16),
          padding: EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }
}
