import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/widgets/crave_chips.dart';

class RenderCraveChips extends StatelessWidget {
  List<String> itemList;

   RenderCraveChips({super.key,required this.itemList} );

  @override
  Widget build(BuildContext context) {
    RxString selectedItem = "".obs;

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
                  selectedItem.value = item;
                },
                isSelected: selectedItem.value == item));

          }),
    );
  }
}
