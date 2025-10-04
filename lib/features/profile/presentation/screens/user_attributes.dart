import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/chip_selector_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/question_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/chips.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class Preference extends StatelessWidget {
  final String title;
  final String subTItle;
  final List<String> chipData;
  final String mapKey;

  Preference(
      {super.key,
      required this.title,
      required this.subTItle,
      required this.chipData,
      required this.mapKey});

  @override
  Widget build(BuildContext context) {
    ChipSelectionController chipSelectionCtrl =
        Get.put(ChipSelectionController());
    EditProfileController editProfileCtrl = Get.find<EditProfileController>();
    var physicalAppearanceList = editProfileCtrl
        .editProfilePhysicalAppearanceList.value.physicalAppearances;
    List<String> physicalAppearanceListNames =
        physicalAppearanceList.map((e) => e.name ?? "").toList();

         List<Question> questionsList = editProfileCtrl.editProfileQuestionsList;

        //var selectNameList = editProfileCtrl.user.interests;

    return WillPopScope(
      onWillPop: () async {
      //  chipSelectionCtrl.selectedChips.clear();
       // chipSelectionCtrl.selectedChips.refresh();
        editProfileCtrl.interestPayload.clear();
        editProfileCtrl.physicalAppearancePayload.clear();
        return true;
      },
      child: Scaffold(
        backgroundColor: Color.fromRGBO(253, 247, 243, 1),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 64.h,
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    child: Icon(
                      PhosphorIcons.arrowLeft(),
                      size: 20.sp,
                      color: Colors.red,
                    ),
                  ),
                ),
                SizedBox(
                  height: 12.h,
                ),
                Text(
                  title,
                  style:
                      TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
                ),
                SizedBox(
                  height: 6.h,
                ),
                Text(
                  subTItle,
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
                ),
                SizedBox(
                  height: 24.h,
                ),
                customSearchBar(),
                SizedBox(
                  height: 24.h,
                ),
                ChipSelectorWidget(
                  chipLabels: chipData,
                ),
                SizedBox(
                  height: 60.h,
                ),

                nextButton(() {
                  Map<String, dynamic> payload = {};
                  if(mapKey == "interests"){

                    var ids = editProfileCtrl.getSelectedInterestId(chipSelectionCtrl.selectedChips);
                    payload = buildIndexedMap("interests", ids);
                   
                    editProfileCtrl.userDataPayload.addAll(payload);
                
                  }else if(mapKey == "physicalAppearance"){
                    var ids = editProfileCtrl.getSelectedPhysicalAppearanceId(chipSelectionCtrl.selectedChips);
                    payload = buildIndexedMap("physicalAppearance", ids);
                   
                    editProfileCtrl.userDataPayload.addAll(payload);

                  }else{
                    return;
                  }

                  editProfileCtrl.updateUserProfile(editProfileCtrl.userDataPayload,false);

                    // editProfileCtrl.userDataPayload.forEach((key, value) {
                    //   print('Key: $key, Value: $value');
                    // });


              
                }),
                SizedBox(
                  height: 30.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}




    // var selectNameList = chipSelectionCtrl.selectedChips.toList();
    //               if (mapKey == "interests") {
    //                 var interestList = editProfileCtrl.editProfileInterestList;

    //                 List<String> selectedInterestIds = interestList
    //                     .value.interests
    //                     .where((interest) =>
    //                         selectNameList.contains(interest.name))
    //                     .map((interest) => interest.id!)
    //                     .toList();

    //                 //  editProfileCtrl.interestPayload =
    //                 //       buildIndexedMap('interests', selectedInterestIds);
    //                 //   editProfileCtrl.interestPayload.forEach((key, value) {
    //                 //     print('Key: $key, Value: $value');
    //                 //   });

    //                 editProfileCtrl.interestPayload = {
    //                   'interests': selectedInterestIds,
    //                 };
    //                  editProfileCtrl.interestPayload.forEach((key, value) {
    //                   print('Key: $key, Value: $value');
    //                 });

    //                 chipSelectionCtrl.selectedChips.clear();
    //                 //chipSelectionCtrl.selectedChips.refresh();

    //                 Navigator.pushReplacement(
    //                   context,
    //                   MaterialPageRoute(
    //                     builder: (_) => Preference(
    //                       title: 'Physical Appearance',
    //                       subTItle: 'Tell us about your appearance...',
    //                       chipData: physicalAppearanceListNames,
    //                       mapKey: 'physicalAppearance',
    //                     ),
    //                   ),
    //                 );

    //                 print("bruhhhhh");
    //               } else if (mapKey == "physicalAppearance") {
    //                 List<String> selectedPhysicalApperanceIds =
    //                     physicalAppearanceList
    //                         .where((interest) =>
    //                             selectNameList.contains(interest.name))
    //                         .map((interest) => interest.id!)
    //                         .toList();

    //                         var load = buildIndexedMap(
    //                     'physicalAppearance', selectedPhysicalApperanceIds);
    //                     load.remove(load.keys.last);
      
    //                 editProfileCtrl.physicalAppearancePayload = load;
    //                 editProfileCtrl.physicalAppearancePayload.forEach((key, value) {
    //                   print('Key: $key, Value: $value');
    //                 });

    //                 chipSelectionCtrl.preference.value = false;
      
    //                  Get.to(
    //                   QuestionScreen(
    //                           ques: questionsList,));
    //               }

    //               // if (mapKey == "interests") {
    //               //   var nameList = chipSelectionCtrl.selectedChips.toList();

    //               //   var interestList = editProfileCtrl.editProfileInterestList;

    //               //   List<String> selectedInterestIds = interestList.interests
    //               //       .where((interest) => nameList.contains(interest.name))
    //               //       .map((interest) => interest.id!)
    //               //       .toList();

    //               //   payloadMap = buildIndexedMap(
    //               //       'interests', selectedInterestIds);
    //               // } else if (mapKey == "physicalAppearance") {
    //               //   payloadMap = buildIndexedMap('physicalAppearance',
    //               //       chipSelectionCtrl.selectedChips.toList());
    //               // }

Widget nextButton(VoidCallback onTap) {
  ChipSelectionController chipSelectionCtrl =
      Get.find<ChipSelectionController>();

  return Obx(() {
    final isMax = chipSelectionCtrl.selectedChips.length >= 5;

    return Container(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: isMax ? onTap : (){}  ,
        child: Container(
          height: 40.h,
          decoration: BoxDecoration(
            color: isMax ? Colors.red : Color.fromRGBO(228, 228, 228, 1),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Center(
            child: Text(
              "Next (${chipSelectionCtrl.selectedChips.length} of 5)",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: isMax ? Colors.white : Color.fromRGBO(151, 151, 151, 1),
              ),
            ),
          ),
        ),
      ),
    );
  });
}

Widget customSearchBar() {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
    decoration: BoxDecoration(
      color: Color.fromRGBO(250, 235, 233, 1),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Container(
      height: 32.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: TextStyle(fontSize: 14.sp),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search',
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.all(6.r),
            // decoration: BoxDecoration(
            //   shape: BoxShape.circle,
            //   border: Border.all(color: Colors.red),
            // ),
            child: Icon(
              PhosphorIconsFill.magnifyingGlass,
              size: 20.sp,
              color: Colors.red,
            ),
          ),
        ],
      ),
    ),
  );
}

Map<String, dynamic> buildIndexedMap(String keyName, List<String> values) {
  Map<String, dynamic> result = {};

  for (int i = 0; i < values.length; i++) {
    result['$keyName[$i]'] = values[i];
  }

  return result;
}
