import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class HomeOptionsContainer extends StatelessWidget {
  String asset;
  double? opacity;
  Color? color;
   HomeOptionsContainer(this.asset, {this.opacity, this.color});

  @override
  Widget build(BuildContext context) {

    Color  contColor= color ?? Colors.white;

    return Container(
    padding: EdgeInsets.all(10.0),
    width: 38.w,
    height: 38.h,
    decoration: BoxDecoration(
    color: contColor.withOpacity(opacity ?? 0.3),
    shape: BoxShape.circle
    ),
    child: SvgPicture.asset(asset, fit: BoxFit.contain,)
    );
    }
    }


