import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class OnboardingOption extends StatelessWidget {
  Enum type;
  String name;
  String asset;
  bool isSelected;
  Function(Enum) onSelect;

  OnboardingOption(
      {super.key,
        required this.name,
      required this.type,
      required this.asset,
      required this.isSelected,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap:(){
          onSelect(type);
        },
        child: Container(
          height: 48.h,
        padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 8),
        margin: const EdgeInsets.only(bottom: 15),
        decoration:
        BoxDecoration(
          color: isSelected ? CraveColors.reddish_orange: CraveColors.cont_bg_grey,
          borderRadius: const BorderRadius.all(Radius.circular(5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularImg(isSvg: isSvg(asset), assetName: asset),
            SizedBox(width: 20.w,),
            Text(
                name,
                style: CraveTextStyles.body2(context).copyWith(fontSize: 14))
          ],
        ),
            ),
      );
  }
  
 bool isSvg(String assetName){
    return assetName.endsWith(".svg");
    
  }



}
