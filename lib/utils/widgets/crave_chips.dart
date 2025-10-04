import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class CraveChips extends StatelessWidget {
  String item;
  bool isSelected;
  VoidCallback onTap;

  CraveChips({super.key,
    required this.item,
    required this.onTap,
    required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(4.r),
                  color: isSelected
                      ? CraveColors.dark_red
                      : CraveColors.cont_bg_grey),
              child: Center(
                child: Text(
                  item,
                  textAlign: TextAlign.center,
                  style: CraveTextStyles.caption1(context)
                      .copyWith(
                      color: isSelected
                          ? Colors.white
                          : CraveColors.dark_red),
                ),
              ),
            )
        )
    );
  }
}
