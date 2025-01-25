import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class GenderIconContainer extends StatelessWidget {
  String asset;
   GenderIconContainer(this.asset);

  @override
  Widget build(BuildContext context) {
    return Container(
          padding: EdgeInsets.all(6.0),
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(
              color: CraveColors.reddish_orange.withOpacity(0.1),
              shape: BoxShape.circle
          ),
          child: CircularImg(isSvg: isSvg(asset), assetName: asset, width: 20,height: 20,)
      );
  }
}
