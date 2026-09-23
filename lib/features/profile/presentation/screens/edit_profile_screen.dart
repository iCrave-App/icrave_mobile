import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/chip_selector_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/question_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/relationship_goals.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/select_gender.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/user_attributes.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/edit_profile_toggle_field.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_appbar.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_chip_tiles.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_tile_option.dart';
import 'package:icrave_mobile/utils/widgets/dotted_box.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../controller/chip_selector_controller.dart';

class EditProfileScreen extends StatelessWidget {
  static const String path = "/editProfileScreen";
  const EditProfileScreen({super.key});

// currently work in progress

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      ChipSelectionController chipSelectionCtrl =
          Get.put(ChipSelectionController());
      EditProfileController editProfileCtrl = Get.find<EditProfileController>();
      final chipCtrl = Get.find<ChipSelectionController>();
      var interestList =
          editProfileCtrl.editProfileInterestList.value.interests;
      var physicalAppearanceList = editProfileCtrl
          .editProfilePhysicalAppearanceList.value.physicalAppearances;
      List<Question> questionsList = editProfileCtrl.editProfileQuestionsList;

      List<String> interestNames =
          interestList.map((e) => e.name ?? "").toList();
      List<String> trimmedInterestNames = interestNames.take(8).toList();

      List<String> physicalAppearanceListNames =
          physicalAppearanceList.map((e) => e.name ?? "").toList();
      List<String> trimmedPhysicalAppearanceListNames =
          physicalAppearanceListNames.take(8).toList();

      return Scaffold(
        appBar: const SettingsAppbar(
          title: "Edit Profile",
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                editPictureGrid(),
                SizedBox(
                  height: 24.h,
                ),
                photoOption(),
                SizedBox(
                  height: 24.h,
                ),
                multiLineTextBox(),
                SizedBox(
                  height: 16.h,
                ),
                settingsTileOption("Relationship Goals", editProfileCtrl.objective.value,
                    PhosphorIcons.heart(), () {
                  Get.to( RelationshipGoals(currentObjective:  editProfileCtrl.objective.value));
                }),
                SizedBox(
                  height: 16.h,
                ),
                settingsChipTiles(
                    "Personality and Interest", 
                    interestNames,
                    selectedChips: editProfileCtrl.selectedInterestLabels,
                    () {
                  chipCtrl.selectedChips =
                      editProfileCtrl.selectedInterestLabels;

                  chipCtrl.selectedChips.forEach((val) {
                    print("vallllll  $val");
                  });
                  chipSelectionCtrl.preference.value = true;
                  Get.to(
                      Preference(
                        title: 'Personality and Interests',
                        subTItle:
                            'Add interests to your profile and connect with people who share your passions. Start with 3-5 interests',
                        chipData: interestNames,
                        mapKey: 'interests',
                      ),
                      transition: Transition.fadeIn);
                }),
                SizedBox(
                  height: 16.h,
                ),
                settingsTileOption("Gender", "Man", PhosphorIcons.genderMale(),
                    () {
                  Get.to(SelectGender());
                }),
                SizedBox(
                  height: 16.h,
                ),
                settingsChipTiles(
                    "Physical Appearance", 
                    physicalAppearanceListNames,
                    selectedChips: editProfileCtrl.selectedPhysicalApppearanceLabels,
                    () {
                  chipCtrl.selectedChips =
                      editProfileCtrl.selectedPhysicalApppearanceLabels;
                  chipCtrl.selectedChips.forEach((val) {
                    print("vallllll  $val");
                  });
                  chipSelectionCtrl.preference.value = true;

                  Get.to(
                      Preference(
                        title: 'Physical Appearance',
                        subTItle:
                            'Tell us about your appearance to add a personal touch to your profile. Start with 3-5 interests',
                        chipData: physicalAppearanceListNames,
                        mapKey: 'physicalAppearance',
                      ),
                      transition: Transition.fadeIn);
                }),
                SizedBox(
                  height: 16.h,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(questionsList.length, (index) {
                    final userAnswer = editProfileCtrl.getUserAnswerForQuestion(questionsList[index].id);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        settingsChipTiles(
                          questionsList[index].question,
                          questionsList[index].options,
                          selectedChips: userAnswer.isNotEmpty ? [userAnswer] : [],
                          () {
                            chipSelectionCtrl.preference.value = false;
                            Get.to(QuestionScreen(
                              ques: questionsList[index],
                              index: index,
                            ));
                            //               }
                          },
                        ),
                        SizedBox(height: 16.h),
                      ],
                    );
                  }),
                ),
                EditProfileToggleField(fieldTitle: "Show my Age"),
                SizedBox(
                  height: 16.h,
                ),
                EditProfileToggleField(fieldTitle: "Show my Distance"),
                SizedBox(
                  height: 30.h,
                ),
                ElevatedButton(
                  onPressed: () async {
                    Get.back();
                    Get.snackbar(
                      "Profile Updated",
                      "Your profile changes have been saved successfully.",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    minimumSize: Size(double.infinity, 48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Text(
                    "Save Changes",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(
                  height: 50.h,
                )
              ],
            ),
          ),
        ),
      );
    });
  }
}

Widget editPictureGrid() {
  EditProfileController editProfileCtrl = Get.find<EditProfileController>();

  return Padding(
    padding: EdgeInsets.only(top: 24.h),
    child: Stack(
      children: [
        SizedBox(
          height: 345.h,
          child: Obx(() {
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: editProfileCtrl.images.length,
              itemBuilder: (context, index) {
                final image = editProfileCtrl.images[index];
                return GestureDetector(
                  onTap: image == null
                      ? () => editProfileCtrl.selectImage(index)
                      : () => editProfileCtrl.removeImage(index),
                  child: imageContainer(image, index),
                );
              },
            );
          }),
        ),
      ],
    ),
  );
}

Widget imageContainer(XFile? image, int index) {
  final editProfileCtrl = Get.find<EditProfileController>();
  ImageProvider? provider;
  if (image != null) {
    if (image.path.startsWith('http://') || image.path.startsWith('https://')) {
      provider = NetworkImage(image.path);
    } else {
      provider = FileImage(File(image.path));
    }
  }

  return Stack(
    fit: StackFit.expand,
    children: [
      DottedBox(),
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: Colors.grey[200],
          image: provider != null
              ? DecorationImage(
                  image: provider,
                  fit: BoxFit.cover,
                )
              : null,
        ),
      ),
      if (image == null)
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            decoration:
                const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            width: 27.w,
            height: 27.h,
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 14,
            ),
          ),
        ),
      if (image != null)
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            width: 27.w,
            height: 27.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.5),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.close,
                color: Colors.white,
                size: 14,
              ),
              onPressed: () {
                editProfileCtrl.removeImage(index);
              },
            ),
          ),
        ),
    ],
  );
}

Widget photoOption() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Photo Option",
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
      ),
      SizedBox(
        height: 8.h,
      ),
      Container(
        // height: 105.h,
        padding: EdgeInsets.only(top: 16.h, bottom: 16.h, left: 16.w),
        decoration: BoxDecoration(
          color: Colors.white, // Optional: background color inside the border
          border: Border.all(
            color: Colors.red, // The red border
            width: 1, // Border thickness
          ),
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "PhotoFinesse",
                  style: TextStyle(
                      fontSize: 16.sp,
                      color: Color.fromRGBO(211, 47, 47, 1),
                      fontWeight: FontWeight.w500),
                ),
                Transform.scale(
                  scale: 0.5,
                  child: Switch(
                    value: true,
                    onChanged: (val) {},
                    activeColor: const Color.fromRGBO(211, 47, 47, 1),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 8.h,
            ),
            Text(
              "Showcase your best self! Our feature automatically selects and displays your most impressive photo first",
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
            )
          ],
        ),
      )
    ],
  );
}

Widget multiLineTextBox() {
  EditProfileController editProfileCtrl = Get.find<EditProfileController>();
  
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'A Little About Me',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
      SizedBox(height: 8.h),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.grey[200], // Light background
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Stack(
          children: [
            TextField(
              controller: editProfileCtrl.bioController,
              maxLines: 6,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'Tell something about yourself',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                counterText: '',
              ),
              onChanged: (text) => editProfileCtrl.updateCharCount(text),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Obx(() => Text(
                '${editProfileCtrl.bioCharCount.value}/300',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              )),
            )
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: ElevatedButton(
          onPressed: () => editProfileCtrl.saveBio(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromRGBO(211, 47, 47, 1),
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            minimumSize: Size(100.w, 30.h),
          ),
          child: Text(
            'Save',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
            ),
          ),
        ),
      ),
    ],
  );
}


void editProfileDetails(List<String> interestNames) {
  Get.to(
      Preference(
        title: 'Personality and Interests',
        subTItle:
            'Add interests to your profile and connect with people who share your passions. Start with 3-5 interests',
        chipData: interestNames,
        mapKey: 'interests',
      ),
      transition: Transition.noTransition);
}
