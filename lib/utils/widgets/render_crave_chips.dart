import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/utils/widgets/crave_chips.dart';

class RenderCraveChips extends StatelessWidget {
  List<String> itemList;

   RenderCraveChips({super.key,required this.itemList} );

  @override
  Widget build(BuildContext context) {
       final forYouCtrl = Get.find<ForYouController>();
    
    final selectedItem = forYouCtrl.selectedItem;


    return  Container(
      height: 40.h,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: itemList.length,
          itemBuilder: (context, index) {
            String item = itemList[index];

            return Obx(() => CraveChips(
                item: item,
                onTap: () {
                    if (forYouCtrl.selectedItem.value == item) {
                      print("resetttinnnn");
                forYouCtrl.resetMatches(); // deselect
              } else {
                forYouCtrl.selectedItem.value = item;
                forYouCtrl.filterMatches(item);
              }
                },
                isSelected: selectedItem.value == item));

          }),
    );
  }
}
