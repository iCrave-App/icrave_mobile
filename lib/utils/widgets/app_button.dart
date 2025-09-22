import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class CraveButton extends StatelessWidget {

  VoidCallback onPressed;

  String text;
  String? asset;
  TextStyle? textStyle;


  CraveButton({required this.onPressed, required this.text, this.textStyle});


  CraveButton.withIcon({required this.onPressed, required this.text, required this.asset, super.key});

  @override
  Widget build(BuildContext context) {

    return Container(
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        gradient: LinearGradient(
          colors: [
           Colors.red.shade700,
            CraveColors.dark_red,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // Make the button transparent
          shadowColor: Colors.transparent, // Remove shadow
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: textStyle ?? CraveTextStyles.body2(context).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white, // Text color white to contrast with gradient
              ),
            ),
            if (asset != null) ...[
              SizedBox(width: 8.w),
              SvgPicture.asset(asset!, fit: BoxFit.contain),
            ],
          ],
        ),
      ),
    );
  }




}
