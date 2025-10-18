import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ICraveErrorState extends StatelessWidget {
  final String message;
  final String subMessage;

  const ICraveErrorState({
    super.key,
    required this.message,
    this.subMessage = "Try again Later!",
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // A Tinder-inspired icon; customize as needed
          PhosphorIcon(
            PhosphorIcons.plugsConnected(PhosphorIconsStyle.light),
            size: 80,
            color: CraveColors.dark_red,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: CraveTextStyles.body2(context).copyWith(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            subMessage,
            style: CraveTextStyles.caption1(context).copyWith(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
