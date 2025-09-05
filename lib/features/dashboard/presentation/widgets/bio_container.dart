import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class BioContainer extends StatelessWidget {
  String text;
  String asset;
  Color? color;
  Color? textColor;
  double? opacity;
  BioContainer({
    super.key,
    this.opacity,
    this.color,
    this.textColor,
    required this.text,
    required this.asset,
  });

  @override
  Widget build(BuildContext context) {
    Color contColor = color ?? Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: contColor.withOpacity(opacity ?? 0.3),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            asset,
            width: 16.w,
            height: 16.h,
            colorFilter:
                ColorFilter.mode(textColor ?? Colors.white, BlendMode.srcIn),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              text,
                softWrap: true,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CraveTextStyles.caption1(context)
                    .copyWith(color: textColor ?? Colors.white, fontSize: 10.sp)),
          ),
        ],
      ),
    );
  }
}
