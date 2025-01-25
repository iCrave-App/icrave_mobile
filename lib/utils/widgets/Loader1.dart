import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

class Loader1 extends StatelessWidget {
  double? height;
  double? width;

   Loader1({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
        return SizedBox(
        height: (height ?? 30).h,
        width: (width ?? 30).w,
        child: Image.asset(
          "${CraveConstants.baseGifs}/loading.gif",
        ));
  }

}
