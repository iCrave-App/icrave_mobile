import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/chip_selector_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';

class ChipSelectorWidget extends StatelessWidget {
  
  final List<String> chipLabels;

  ChipSelectorWidget({required this.chipLabels});

  final ChipSelectionController controller = Get.put(ChipSelectionController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            // border: Border.all(color: Colors.redAccent), // Optional border
          ),
          child: Wrap(
            spacing: 4.w,
            runSpacing: 8.h,
            children: chipLabels.map((label) {
              bool selected = controller.isSelected(label);
              return GestureDetector(
                onTap: () {
                  if (controller.preference.value) {
                    controller.toggleChip(label);
                  }else{
                    controller.selectAnswer(label);
                  }
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: selected ? Colors.redAccent : Colors.transparent,
                    border: Border.all(
                      color: Colors.redAccent,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    label,
                    style: GoogleFonts.barlow(
                      textStyle: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: selected ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ));
  }
}
