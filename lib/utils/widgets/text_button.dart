import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class CraveTextButton extends StatelessWidget {
  VoidCallback onPressed;

  String text;

  String? asset;

  CraveTextButton({required this.onPressed, required this.text});


  CraveTextButton.withIcon({super.key,  required this.onPressed, required this.text,  required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      child: TextButton(
        style: TextButton.styleFrom(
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
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: CraveColors
                    .dark_red, // Text color white to contrast with gradient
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
