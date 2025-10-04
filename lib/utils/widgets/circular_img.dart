import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

class CircularImg extends StatelessWidget {
  bool isSvg;
  String assetName;
  double? width;
  double? height;

   CircularImg({
     super.key,
     required this.isSvg,
     required this.assetName,
     this.width,
     this.height,
   });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 32.w, // Width of the container
      height: height ?? 32.h, // Height of the container
      decoration: const BoxDecoration(
        color: Colors.transparent, // Background color for the container
        shape: BoxShape.circle, // Makes the container circular
      ),
      child: isSvg ? SvgPicture.asset(assetName, fit: BoxFit.cover,)  : Image.asset(assetName, fit: BoxFit.cover,),
    );
  }
}
