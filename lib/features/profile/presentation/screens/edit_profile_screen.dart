import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/chip_selector_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/question_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/relationship_goals.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/select_gender.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/user_attributes.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/edit_profile_toggle_field.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_appbar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/dotted_box.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class EditProfileScreen extends StatelessWidget {
  static const String path = "/editProfileScreen";
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChipSelectionController chipSelectionCtrl = Get.put(ChipSelectionController());
    final EditProfileController editProfileCtrl = Get.find<EditProfileController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const SettingsAppbar(title: "Edit Profile"),
      body: Obx(() {
        final interestList = editProfileCtrl.editProfileInterestList.value.interests;
        final physicalAppearanceList = editProfileCtrl.editProfilePhysicalAppearanceList.value.physicalAppearances;
        final List<Question> questionsList = editProfileCtrl.editProfileQuestionsList;

        final List<String> interestNames = interestList.map((e) => e.name ?? "").toList();
        final List<String> physicalAppearanceListNames = physicalAppearanceList.map((e) => e.name ?? "").toList();

        final selectedInterests = editProfileCtrl.selectedInterestLabels;
        final selectedAppearances = editProfileCtrl.selectedPhysicalApppearanceLabels;

        // Calculate profile strength
        final filledPhotosCount = editProfileCtrl.images.nonNulls.length;
        final hasBio = editProfileCtrl.bioController.text.trim().length >= 10;
        final hasObjective = editProfileCtrl.objective.value.isNotEmpty;
        final interestsCount = selectedInterests.length;
        final answeredQuestionsCount = questionsList.where((q) {
          return editProfileCtrl.getUserAnswerForQuestion(q.id).isNotEmpty;
        }).length;

        double strength = 0.0;
        strength += (filledPhotosCount / 6.0).clamp(0.0, 1.0) * 0.35;
        if (hasBio) strength += 0.20;
        if (hasObjective) strength += 0.15;
        strength += (interestsCount / 5.0).clamp(0.0, 1.0) * 0.15;
        strength += (answeredQuestionsCount / 3.0).clamp(0.0, 1.0) * 0.15;
        final strengthPercentage = (strength * 100).toInt().clamp(10, 100);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Profile Strength & Insights Meter
              _buildProfileStrengthCard(strengthPercentage, filledPhotosCount, hasBio),
              SizedBox(height: 24.h),

              // 2. Photos & Media Grid (6 smart slots with Cover badge)
              _buildSectionHeader(
                title: "Photos & Media",
                subtitle: "Add at least 2 photos. First photo is your main cover.",
                icon: PhosphorIcons.camera(),
              ),
              SizedBox(height: 12.h),
              _buildPhotoGrid(editProfileCtrl),
              SizedBox(height: 12.h),
              _buildPhotoFinesseCard(),
              SizedBox(height: 24.h),

              // 3. Bio / About Me
              _buildSectionHeader(
                title: "About Me",
                subtitle: "Share what makes you unique, hobbies, or cravings.",
                icon: PhosphorIcons.pencilLine(),
                trailing: Text(
                  "${editProfileCtrl.bioCharCount.value}/300",
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: editProfileCtrl.bioCharCount.value > 280
                        ? Colors.red
                        : Colors.grey[600],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              _buildBioCard(editProfileCtrl),
              SizedBox(height: 24.h),

              // 4. Basics & Intentions
              _buildSectionHeader(
                title: "Basics & Intentions",
                subtitle: "What are you looking for on iCrave?",
                icon: PhosphorIcons.heart(),
              ),
              SizedBox(height: 12.h),
              _buildBasicsCard(editProfileCtrl),
              SizedBox(height: 24.h),

              // 5. Passions & Interests
              _buildSectionHeader(
                title: "Passions & Interests",
                subtitle: "Connect with people who share your vibe.",
                icon: PhosphorIcons.sparkle(),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: CraveColors.dark_red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    "${selectedInterests.length} selected",
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: CraveColors.dark_red,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              _buildInterestsCard(
                selectedInterests: selectedInterests,
                allInterestNames: interestNames,
                chipSelectionCtrl: chipSelectionCtrl,
                editProfileCtrl: editProfileCtrl,
              ),
              SizedBox(height: 24.h),

              // 6. Physical Appearance
              _buildSectionHeader(
                title: "Physical Appearance",
                subtitle: "Personal attributes to complete your profile.",
                icon: PhosphorIcons.userCheck(),
              ),
              SizedBox(height: 12.h),
              _buildAppearanceCard(
                selectedAppearances: selectedAppearances,
                allAppearanceNames: physicalAppearanceListNames,
                chipSelectionCtrl: chipSelectionCtrl,
                editProfileCtrl: editProfileCtrl,
              ),
              SizedBox(height: 24.h),

              // 7. Lifestyle & Prompts
              if (questionsList.isNotEmpty) ...[
                _buildSectionHeader(
                  title: "Lifestyle & Icebreakers",
                  subtitle: "Answer prompts to give matches easy openers.",
                  icon: PhosphorIcons.chatCircleText(),
                ),
                SizedBox(height: 12.h),
                _buildQuestionsSection(
                  questionsList: questionsList,
                  editProfileCtrl: editProfileCtrl,
                  chipSelectionCtrl: chipSelectionCtrl,
                ),
                SizedBox(height: 24.h),
              ],

              // 8. Profile Privacy Settings
              _buildSectionHeader(
                title: "Privacy & Controls",
                subtitle: "Control what other users see on your card.",
                icon: PhosphorIcons.shieldCheck(),
              ),
              SizedBox(height: 12.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  children: [
                    EditProfileToggleField(fieldTitle: "Show my Age"),
                    Divider(height: 16.h, color: Colors.grey[200]),
                    EditProfileToggleField(fieldTitle: "Show my Distance"),
                  ],
                ),
              ),
              SizedBox(height: 32.h),

              // 9. Save Changes Button
              ElevatedButton(
                onPressed: () async {
                  await editProfileCtrl.saveCompleteProfile();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: CraveColors.dark_red,
                  minimumSize: Size(double.infinity, 52.h),
                  elevation: 2,
                  shadowColor: CraveColors.dark_red.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill), color: Colors.white, size: 20.sp),
                    SizedBox(width: 8.w),
                    Text(
                      "Save Profile Changes",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 48.h),
            ],
          ),
        );
      }),
    );
  }

  // --- Helper Widgets ---

  Widget _buildProfileStrengthCard(int strengthPercentage, int photoCount, bool hasBio) {
    Color progressColor;
    String statusText;
    String tipText;

    if (strengthPercentage >= 80) {
      progressColor = Colors.green;
      statusText = "Looking Sharp! 🔥";
      tipText = "Your profile is primed for maximum visibility and cravings.";
    } else if (strengthPercentage >= 50) {
      progressColor = Colors.orange;
      statusText = "Getting There! ✨";
      tipText = photoCount < 3
          ? "Add ${3 - photoCount} more photos to double your match rate."
          : "Complete your bio and prompts for 2.5x more replies.";
    } else {
      progressColor = CraveColors.dark_red;
      statusText = "Profile Incomplete ⚡";
      tipText = "Complete your bio and photos to unlock full matching potential.";
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: progressColor.withOpacity(0.2), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: progressColor.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: progressColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
                      color: progressColor,
                      size: 16.sp,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Profile Strength",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: progressColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  "$strengthPercentage% • $statusText",
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: progressColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: strengthPercentage / 100.0,
              minHeight: 6.h,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            tipText,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required PhosphorIconData icon,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: CraveColors.dark_red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: CraveColors.dark_red, size: 16.sp),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildPhotoGrid(EditProfileController editProfileCtrl) {
    // 6 photo slots
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 0.8,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        final image = index < editProfileCtrl.images.length ? editProfileCtrl.images[index] : null;
        final isCover = index == 0;

        return _buildPhotoSlot(
          image: image,
          index: index,
          isCover: isCover,
          onTapAdd: () => editProfileCtrl.selectImage(index),
          onTapRemove: () => editProfileCtrl.removeImage(index),
        );
      },
    );
  }

  Widget _buildPhotoSlot({
    required XFile? image,
    required int index,
    required bool isCover,
    required VoidCallback onTapAdd,
    required VoidCallback onTapRemove,
  }) {
    ImageProvider? provider;
    if (image != null) {
      if (image.path.startsWith('http://') || image.path.startsWith('https://')) {
        provider = NetworkImage(image.path);
      } else {
        provider = FileImage(File(image.path));
      }
    }

    if (image != null && provider != null) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: provider,
                fit: BoxFit.cover,
              ),
              // Cover Photo Badge
              if (isCover)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.8),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(PhosphorIcons.star(PhosphorIconsStyle.fill), color: Colors.amber, size: 11.sp),
                        SizedBox(width: 4.w),
                        Text(
                          "Cover",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // Remove button
              Positioned(
                top: 6.h,
                right: 6.w,
                child: GestureDetector(
                  onTap: onTapRemove,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Empty slot
    return GestureDetector(
      onTap: onTapAdd,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isCover ? CraveColors.dark_red.withOpacity(0.5) : Colors.grey.withOpacity(0.3),
            width: isCover ? 1.5 : 1.0,
            style: BorderStyle.solid,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: isCover
                    ? CraveColors.dark_red.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: isCover ? CraveColors.dark_red : Colors.grey[600],
                size: 18.sp,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              isCover ? "Main Photo" : "Add Photo",
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: isCover ? FontWeight.w700 : FontWeight.w500,
                color: isCover ? CraveColors.dark_red : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoFinesseCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: CraveColors.dark_red.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: CraveColors.dark_red.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: CraveColors.dark_red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(PhosphorIcons.sparkle(PhosphorIconsStyle.fill), color: CraveColors.dark_red, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Smart Best Photo",
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: CraveColors.dark_red,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Automatically showcases your most impressive photo first to maximize your matches.",
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: true,
              onChanged: (_) {},
              activeColor: CraveColors.dark_red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBioCard(EditProfileController editProfileCtrl) {
    final quickPrompts = [
      "☕ Coffee fanatic",
      "✈️ Travel enthusiast",
      "🍕 Foodie at heart",
      "🎧 Music & podcasts",
      "💪 Fitness & wellness",
      "🐶 Dog lover",
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: editProfileCtrl.bioController,
            maxLines: 4,
            maxLength: 300,
            style: TextStyle(fontSize: 14.sp, color: Colors.black87, height: 1.4),
            decoration: InputDecoration(
              hintText: "Write a captivating bio... What makes you smile, your ideal weekend, or what you're craving right now.",
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontSize: 13.sp,
                height: 1.4,
              ),
              border: InputBorder.none,
              counterText: '',
            ),
            onChanged: (text) => editProfileCtrl.updateCharCount(text),
          ),
          Divider(height: 16.h, color: Colors.grey[200]),
          Text(
            "Quick Inspiration (tap to add):",
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: quickPrompts.map((prompt) {
              return GestureDetector(
                onTap: () {
                  final current = editProfileCtrl.bioController.text;
                  if (!current.contains(prompt)) {
                    final updated = current.isEmpty ? prompt : "$current • $prompt";
                    if (updated.length <= 300) {
                      editProfileCtrl.bioController.text = updated;
                      editProfileCtrl.updateCharCount(updated);
                    }
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: Colors.grey[300]!, width: 0.8),
                  ),
                  child: Text(
                    prompt,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicsCard(EditProfileController editProfileCtrl) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildClickableTile(
            icon: PhosphorIcons.heart(PhosphorIconsStyle.fill),
            iconColor: CraveColors.dark_red,
            title: "Relationship Goals",
            value: editProfileCtrl.objective.value.isNotEmpty
                ? editProfileCtrl.objective.value
                : "Not set",
            onTap: () {
              Get.to(() => RelationshipGoals(currentObjective: editProfileCtrl.objective.value));
            },
          ),
          Divider(height: 1.h, indent: 56.w, endIndent: 16.w, color: Colors.grey[200]),
          _buildClickableTile(
            icon: PhosphorIcons.genderMale(PhosphorIconsStyle.regular),
            iconColor: Colors.blue,
            title: "Gender",
            value: "Man",
            onTap: () {
              Get.to(() => SelectGender());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildClickableTile({
    required PhosphorIconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 18.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14.sp, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildInterestsCard({
    required List<String> selectedInterests,
    required List<String> allInterestNames,
    required ChipSelectionController chipSelectionCtrl,
    required EditProfileController editProfileCtrl,
  }) {
    final chipCtrl = Get.find<ChipSelectionController>();

    void openInterestsSelector() {
      chipCtrl.selectedChips = editProfileCtrl.selectedInterestLabels;
      chipSelectionCtrl.preference.value = true;
      Get.to(
        () => Preference(
          title: 'Personality and Interests',
          subTItle: 'Add interests to your profile and connect with people who share your passions. Start with 3-5 interests',
          chipData: allInterestNames,
          mapKey: 'interests',
        ),
        transition: Transition.fadeIn,
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (selectedInterests.isNotEmpty) ...[
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ...selectedInterests.map((interest) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: CraveColors.dark_red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: CraveColors.dark_red.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(PhosphorIcons.sparkle(PhosphorIconsStyle.fill), size: 12.sp, color: CraveColors.dark_red),
                        SizedBox(width: 5.w),
                        Text(
                          interest,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: CraveColors.dark_red,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                GestureDetector(
                  onTap: openInterestsSelector,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 14.sp, color: Colors.grey[700]),
                        SizedBox(width: 4.w),
                        Text(
                          "Edit Interests",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Column(
                  children: [
                    Text(
                      "No interests selected yet",
                      style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]),
                    ),
                    SizedBox(height: 8.h),
                    OutlinedButton.icon(
                      onPressed: openInterestsSelector,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text("Select Interests"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CraveColors.dark_red,
                        side: BorderSide(color: CraveColors.dark_red),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppearanceCard({
    required List<String> selectedAppearances,
    required List<String> allAppearanceNames,
    required ChipSelectionController chipSelectionCtrl,
    required EditProfileController editProfileCtrl,
  }) {
    final chipCtrl = Get.find<ChipSelectionController>();

    void openAppearanceSelector() {
      chipCtrl.selectedChips = editProfileCtrl.selectedPhysicalApppearanceLabels;
      chipSelectionCtrl.preference.value = true;
      Get.to(
        () => Preference(
          title: 'Physical Appearance',
          subTItle: 'Tell us about your appearance to add a personal touch to your profile. Start with 3-5 interests',
          chipData: allAppearanceNames,
          mapKey: 'physicalAppearance',
        ),
        transition: Transition.fadeIn,
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (selectedAppearances.isNotEmpty) ...[
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ...selectedAppearances.map((attr) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.purple.withOpacity(0.3)),
                    ),
                    child: Text(
                      attr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple[800],
                      ),
                    ),
                  );
                }),
                GestureDetector(
                  onTap: openAppearanceSelector,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 14.sp, color: Colors.grey[700]),
                        SizedBox(width: 4.w),
                        Text(
                          "Edit Attributes",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Column(
                  children: [
                    Text(
                      "No physical attributes added yet",
                      style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]),
                    ),
                    SizedBox(height: 8.h),
                    OutlinedButton.icon(
                      onPressed: openAppearanceSelector,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text("Add Attributes"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.purple[800],
                        side: BorderSide(color: Colors.purple[800]!),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionsSection({
    required List<Question> questionsList,
    required EditProfileController editProfileCtrl,
    required ChipSelectionController chipSelectionCtrl,
  }) {
    return Column(
      children: List.generate(questionsList.length, (index) {
        final question = questionsList[index];
        final userAnswer = editProfileCtrl.getUserAnswerForQuestion(question.id);
        final isAnswered = userAnswer.isNotEmpty;

        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    PhosphorIcons.quotes(PhosphorIconsStyle.fill),
                    color: CraveColors.dark_red,
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      question.question,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              if (isAnswered)
                GestureDetector(
                  onTap: () {
                    chipSelectionCtrl.preference.value = false;
                    Get.to(() => QuestionScreen(ques: question, index: index));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: CraveColors.dark_red.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: CraveColors.dark_red.withOpacity(0.25)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            userAnswer,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: CraveColors.dark_red,
                            ),
                          ),
                        ),
                        Icon(PhosphorIcons.pencilSimple(), size: 14.sp, color: CraveColors.dark_red),
                      ],
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: () {
                    chipSelectionCtrl.preference.value = false;
                    Get.to(() => QuestionScreen(ques: question, index: index));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 16.sp, color: Colors.grey[600]),
                        SizedBox(width: 6.w),
                        Text(
                          "Answer Prompt",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
