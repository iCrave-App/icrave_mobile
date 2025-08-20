import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
class RelationshipGoals extends StatefulWidget {
  final String currentObjective;
  const RelationshipGoals({super.key, required this.currentObjective});

  @override
  State<RelationshipGoals> createState() => _RelationshipGoalsState();
}

class _RelationshipGoalsState extends State<RelationshipGoals> {
  int? selectedIndex; // Index of selected option
  final editProfileCtrl = Get.find<EditProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(253, 247, 243, 1),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 64.h),
              GestureDetector(
                onTap: () => Get.back(),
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
              SizedBox(height: 12.h),
              Text(
                "What's your heart craving for?",
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 6.h),
              Text(
                "There's something for every craving",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
              ),
              SizedBox(height: 62.h),

              // Render options dynamically
              ...List.generate(relationshipGoals.length, (index) {
                final goal = relationshipGoals[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: RelationshipGoalsOption(
                    title: goal['title']!,
                    iconPath: goal['icon']!,
                    isSelected: selectedIndex == index,
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                        editProfileCtrl.userDataPayload.addAll(buildObjectivePayload(goal['title']??""));

                  editProfileCtrl.updateUserProfile(editProfileCtrl.userDataPayload, false);

                        
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}


final List<Map<String, String>> relationshipGoals = [
  {
    "title": "Long Lasting Craving",
    "icon": "assets/images/heartlock.png",
  },
  {
    "title": "Long-term but still open to short",
    "icon": "assets/images/heart.png",
  },
  {
    "title": "Fun Fling Craving",
    "icon": "assets/images/fun_fling.png",
  },
  {
    "title": "Short-term but still open to Long",
    "icon": "assets/images/love_handshake.png",
  },
  {
    "title": "New Friends",
    "icon": "assets/images/new_friends.png",
  },
  {
    "title": "Free Styling",
    "icon": "assets/images/free_styling.png",
  },
];


Widget RelationshipGoalsOption({
  required String title,
  required String iconPath,
  required VoidCallback onTap,
  bool isSelected = false,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Color.fromRGBO(22, 22, 22, 0.05),
        borderRadius: BorderRadius.circular(4.r),
        border: isSelected ? Border.all(color: Colors.red.shade400, width: 0.5.w) : null
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                iconPath,
                height: 32.h,
                width: 32.w,
                //color: Color.fromRGBO(211, 47, 47, 1),
              ),
              SizedBox(width: 32.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        
        ],
      ),
    ),
  );
}

Map<String, dynamic> buildObjectivePayload(String answer) {
  Map<String, dynamic> payload = {
    "objective" : answer
  };


  // Only add to payload if user has selected an answe

  // for (int i = 0; i < questionsList.length; i++) {
  //   final question = questionsList[i];

  //   // Only add to payload if user has selected an answer
  //   if (selectedAnswer.isNotEmpty) {
  //     payload['answers[$i][questionId]'] = question.id;
  //     payload['answers[$i][answer]'] = selectedAnswer;
  //   }
  // }

  return payload;
}