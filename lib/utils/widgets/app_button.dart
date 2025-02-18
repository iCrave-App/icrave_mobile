import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class CraveButton extends StatelessWidget {

  VoidCallback onPressed;

  String text;
  String? asset;


  CraveButton({required this.onPressed, required this.text});


  CraveButton.withIcon({required this.onPressed, required this.text, required this.asset, super.key});

  @override
  Widget build(BuildContext context) {

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: [
           CraveColors.reddish_orange,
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
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: TextStyle(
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
