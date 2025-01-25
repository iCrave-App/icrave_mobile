import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class HomeOptionsContainer extends StatelessWidget {
  String asset;
   HomeOptionsContainer(this.asset);

  @override
  Widget build(BuildContext context) {

    return Container(
    padding: EdgeInsets.all(8.0),
    width: 36.w,
    height: 36.h,
    decoration: BoxDecoration(
    color: Colors.grey.withOpacity(0.3),
    shape: BoxShape.circle
    ),
    child: CircularImg(isSvg: isSvg(asset), assetName: asset, width: 20,height: 20,)
    );
    }
    }


