import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class LoginOptionButton extends StatelessWidget {
  final String assetName;
  final VoidCallback? action;
  final String name;

  const LoginOptionButton({
    super.key,
    required this.name,
    required this.assetName,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = action == null;
    return SizedBox(
      width: 400.w,
      height: 40.h,
      child: ElevatedButton.icon(
        onPressed: action,
        icon: Opacity(
          opacity: isDisabled ? 0.4 : 1.0,
          child: SvgPicture.asset(
            assetName,
            height: 24,
            width: 24,
          ),
        ),
        label: Text(name),
        style: ElevatedButton.styleFrom(
          backgroundColor: isDisabled ? Colors.grey[300] : CraveColors.white,
          foregroundColor: isDisabled ? Colors.grey[600] : CraveColors.login_text_color,
          textStyle: const TextStyle(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }
}
