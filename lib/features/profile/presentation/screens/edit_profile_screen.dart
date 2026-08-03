import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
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
                voiceGreetingSection(context),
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

Widget voiceGreetingSection(BuildContext context) {
  final editProfileCtrl = Get.find<EditProfileController>();
  
  return FutureBuilder<UserData?>(
    future: editProfileCtrl.getUserFromStorage(),
    builder: (context, snapshot) {
      final user = snapshot.data;
      final hasVoiceBio = user?.voiceBioUrl != null && user!.voiceBioUrl!.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Voice Greeting",
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: Colors.black),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey[300]!, width: 1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Icon(
                  hasVoiceBio ? Icons.volume_up : Icons.mic_none,
                  color: Colors.red,
                  size: 28.sp,
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasVoiceBio ? "Voice Intro Attached" : "Add a Voice Greeting",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        hasVoiceBio
                            ? "Duration: ${user?.voiceBioDuration}s"
                            : "Let others hear your voice! Record a 10s intro.",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const VoiceRecorderWidget(),
                    ).then((_) {
                      editProfileCtrl.loadUserDetails();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    hasVoiceBio ? "Record New" : "Record",
                    style: TextStyle(color: Colors.white, fontSize: 12.sp),
                  ),
                )
              ],
            ),
          )
        ],
      );
    },
  );
}

class VoiceRecorderWidget extends StatefulWidget {
  const VoiceRecorderWidget({super.key});

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  int _secondsRecorded = 0;
  Timer? _timer;
  String? _recordedFilePath;

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/voice_bio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );

        setState(() {
          _isRecording = true;
          _secondsRecorded = 0;
          _recordedFilePath = null;
        });

        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _secondsRecorded++;
          });
        });
      }
    } catch (e) {
      Get.snackbar("Error", "Could not start recording: $e");
    }
  }

  void _stopRecording() async {
    _timer?.cancel();
    final path = await _audioRecorder.stop();
    setState(() {
      _isRecording = false;
      _recordedFilePath = path;
    });
  }

  void _playPreview() async {
    if (_recordedFilePath == null) return;
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      await _audioPlayer.play(DeviceFileSource(_recordedFilePath!));
      setState(() {
        _isPlaying = true;
      });
      _audioPlayer.onPlayerComplete.listen((event) {
        setState(() {
          _isPlaying = false;
        });
      });
    }
  }

  void _uploadVoice() async {
    if (_recordedFilePath == null) return;
    final editProfileCtrl = Get.find<EditProfileController>();
    await editProfileCtrl.uploadVoiceBio(_recordedFilePath!, _secondsRecorded);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "Record Your Voice Greeting",
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          SizedBox(height: 8.h),
          Text(
            "Introduce yourself in 10-15 seconds. Make it sound fun!",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
          SizedBox(height: 32.h),
          Text(
            "00:${_secondsRecorded.toString().padLeft(2, '0')}",
            style: TextStyle(
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
              color: _isRecording ? Colors.red : Colors.black,
            ),
          ),
          SizedBox(height: 24.h),
          if (!_isRecording && _recordedFilePath == null)
            GestureDetector(
              onTap: _startRecording,
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: 40.sp,
                ),
              ),
            ),
          if (_isRecording)
            GestureDetector(
              onTap: _stopRecording,
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.stop,
                  color: Colors.white,
                  size: 40.sp,
                ),
              ),
            ),
          if (!_isRecording && _recordedFilePath != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _recordedFilePath = null;
                      _secondsRecorded = 0;
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  iconSize: 32.sp,
                ),
                GestureDetector(
                  onTap: _playPreview,
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 32.sp,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _uploadVoice,
                  icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                  iconSize: 32.sp,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              "Tap Play to preview or Check to upload",
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            ),
          ],
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

