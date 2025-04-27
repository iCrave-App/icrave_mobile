import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class HomeOptionsContainer extends StatelessWidget {
  Icon icon;
  double? opacity;
  Color? color;
  VoidCallback onTap;
   HomeOptionsContainer({required this.icon, required this.onTap,  this.opacity,  this.color});

  @override
  Widget build(BuildContext context) {

    Color  contColor= color ?? Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
      color: contColor.withOpacity(opacity ?? 0.5),
      shape: BoxShape.circle
      ),
      child: Center(child: icon)
      ),
    );
    }
    }


