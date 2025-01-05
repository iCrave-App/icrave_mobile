import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/core/constants/app_colors.dart';

class LoginOptionButton extends StatelessWidget {
 String assetName;
 VoidCallback action;
 String name;

 LoginOptionButton({required this.name,required this.assetName, required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action,
      child: Container(
          decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8.0),
      ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(assetName),
            SizedBox(width: 18.w,),
            Text(name,style: const TextStyle(color: AppColors.vivid_red_orange,fontSize: 16, fontWeight: FontWeight.w500),)
          ],
        ),
      ),
    );
  }
}
