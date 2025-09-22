import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class HomeOptionsContainer extends StatefulWidget {
  Icon icon;
  Icon onClickIcon;
  double? opacity;
  Color? color;
  VoidCallback onTap;
   HomeOptionsContainer({required this.icon,required this.onClickIcon, required this.onTap,  this.opacity,  this.color});

  @override
  State<HomeOptionsContainer> createState() => _HomeOptionsContainerState();
}

class _HomeOptionsContainerState extends State<HomeOptionsContainer> {
  @override
  Widget build(BuildContext context) {

    Color  contColor= widget.color ?? Colors.white;
    bool onClick=false;

    return GestureDetector(
      onTap:(){
        setState(() {
          onClick=true;
        });
        widget.onTap();
        },
      child: Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
      color: contColor.withOpacity(widget.opacity ?? 0.5),
      shape: BoxShape.circle
      ),
      child: Center(child: onClick ? widget.onClickIcon : widget.icon)
      ),
    );
    }
}


