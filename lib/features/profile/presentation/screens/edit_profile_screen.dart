import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/relationship_goals.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/select_gender.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/user_attributes.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_appbar.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_chip_tiles.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_tile_option.dart';
import 'package:icrave_mobile/utils/widgets/dotted_box.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

// currently work in progress
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SettingsAppbar(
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
              settingsTileOption("Relationship Goals", "Long Lasting Craving",
                  PhosphorIcons.heart(), () {
                Get.to(const RelationshipGoals());
              }),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles("Personality and Interest", [
                "Music Lover",
                "Photography",
                "Painting",
                "Writing",
                "Compassionate",
                "Loyal",
                "Self-Assured",
                "Honest"
              ], () {
                Get.to(const Preference(
                  title: 'Personality and Interests',
                  subTItle:
                      'Add interests to your profile and connect with people who share your passions. Start with 3-5 interests',
                  chipData: [
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest",
                    "Respectful",
                    "Outgoing",
                    "Adventurous",
                    "Chill",
                    "Flirty",
                    "Playful",
                    "Smart",
                    "Curious",
                    "Creative",
                    "Artistic",
                    "Ambitious",
                    "Independent",
                    "Romantic",
                    "Supportive",
                    "Family-Oriented",
                    "Open-Minded",
                    "Spiritual",
                    "Listener",
                    "Communicator",
                    "Movies",
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Gym Enthusiast",
                    "Yoga",
                    "Meditation",
                    "Dancing",
                    "Sports Lover",
                    "Outdoor Adventure",
                    "Wine Lover",
                    "Foodie",
                    "Vegan",
                    "Travel Enthusiast",
                    "Gamer",
                  ],
                ));
              }),
              SizedBox(
                height: 16.h,
              ),
              settingsTileOption(
                  "Gender", "Man", PhosphorIcons.genderMale(), () {
                    Get.to(SelectGender());
                  }),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles("Physical Appearance", [
                "Music Lover",
                "Photography",
                "Painting",
                "Writing",
                "Compassionate",
                "Loyal",
                "Self-Assured",
                "Honest"
              ], () {
                Get.to(const Preference(
                  title: 'Physical Attractions',
                  subTItle:
                      'Tell us about your appearance to add a personal touch to your profile. Start with 3-5 interests',
                  chipData: [
                    "Petite",
                    "Slim",
                    "Athletic",
                    "Curvy",
                    "Plus Sized",
                    "Tall",
                    "Average",
                    "Short",
                    "Hourglass",
                    "Pear",
                    "Apple",
                    "Rectangle",
                    "Long Legs",
                    "Defined waist",
                    "Balanced Frame",
                    "Fair Complexion",
                    "Brown Skin",
                    "Smooth",
                    "Freckled",
                    "Tan",
                    "Glowing",
                    "Deep",
                    "Causal",
                    "Elegant",
                    "Trendy",
                    "Sporty",
                    "Edgy",
                    "Minimalist",
                    "Chic",
                    "Glamorous",
                    "Natural Look",
                    "Bold Make Up",
                    "Minimal Make Up",
                    "Fit",
                    "Curvy",
                    "Muscular",
                    "Confident",
                    "Relaxed",
                    "Graceful",
                    "Tattoos",
                    "Piercings",
                    "Light Scent",
                    "Fragrance",
                    "Poise"
                  ],
                ));
              }),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Physical Appearance",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Your Drinking Style",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Your Smoking Habit",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Workout",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Pets",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Date Type and Settings",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Your communication style",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "How do you receive love?",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "Your education level",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              settingsChipTiles(
                  "You Zodiac sign",
                  [
                    "Music Lover",
                    "Photography",
                    "Painting",
                    "Writing",
                    "Compassionate",
                    "Loyal",
                    "Self-Assured",
                    "Honest"
                  ],
                  () {}),
              SizedBox(
                height: 16.h,
              ),
              editProfileToggleField(fieldTitle: "Show my Age", value: true),
              SizedBox(
                height: 16.h,
              ),
              editProfileToggleField(
                  fieldTitle: "Show my Distance", value: true),
              SizedBox(
                height: 50.h,
              )
            ],
          ),
        ),
      ),
    );
  }
}

Widget editPictureGrid() {
  OnboardingController onboardingCtrl = Get.find<OnboardingController>();

  return Padding(
    padding: EdgeInsets.only(top: 24.h),
    child: Stack(
      children: [
        SizedBox(
          height: 345.h,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                child: imageContainer(null, index),
              );
            },
          ),
        ),
        // Uncomment when needed:
        // Align(
        //   alignment: Alignment.bottomCenter,
        //   child: CraveButton(
        //     onPressed: () {
        //       onboardingCtrl.completeUserProfile();
        //     },
        //     text: "Done",
        //   ),
        // ),
      ],
    ),
  );
}

Widget imageContainer(XFile? image, index) {
  return Stack(
    fit: StackFit.expand,
    children: [
      DottedBox(),
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          /*
            border: Border.all(
              color: image == null ? Colors.grey : Colors.transparent,
              style: image == null
                  ? BorderStyle.solid
                  : BorderStyle.none,
              width: 2,
            ),

             */
          color: Colors.grey[200],
          image: image != null
              ? DecorationImage(
                  image: FileImage(File(image.path)),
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
                padding: EdgeInsets.only(right: 1.0),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 14,
                ),
                onPressed: () {} // onboardingCtrl.removeImage(index),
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
              // controller: _controller,
              maxLines: 6,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'Tell something about yourself',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                counterText: '', // We'll build our own counter
              ),
              //onChanged: (_) => setState(() {}),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Text(
                '300',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            )
          ],
        ),
      ),
    ],
  );
}

Widget editProfileToggleField({
  required String fieldTitle,
  required bool value,
  //required Function(bool) onChanged,
}) {
  return Container(
    height: 52.h,
    decoration: BoxDecoration(
        border: Border.all(color: Color.fromRGBO(211, 47, 47, 1)),
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r)),
    //margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.fromLTRB(16.w, 16.h, 24.w, 16.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          fieldTitle,
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16.sp,
            color: Colors.black,
          ),
        ),
        Transform.scale(
          scale: 0.5,
          child: Switch(
            value: value,
            onChanged: (val) {},
            activeColor: const Color.fromRGBO(211, 47, 47, 1),
          ),
        ),
      ],
    ),
  );
}
