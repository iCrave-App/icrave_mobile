import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/dotted_box.dart';
import 'package:image_picker/image_picker.dart';

class PictureUpload extends StatefulWidget {
  static const String path = "/pictureupload";

  @override
  State<PictureUpload> createState() => _PictureUploadState();
}

class _PictureUploadState extends State<PictureUpload> {
  OnboardingController onboardingCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Share your favourite snaps!",
        subText:
            "Start with 2 photos, then upload 4 or more to make your profile shine",
      ),
      body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Stack(
            children: [
              Obx(
                () => GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: onboardingCtrl.images.length,
                  itemBuilder: (context, index) {
                    XFile? image = onboardingCtrl.images[index];
                    return GestureDetector(
                        onTap: image == null
                            ? () => onboardingCtrl.selectImage(index)
                            : () => onboardingCtrl.removeImage(index),
                        child: imageContainer(image, index));
                  },
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: CraveButton(
                    onPressed: () {
                      onboardingCtrl.completeUserProfile();
                    },
                    text: "Done"),
              ),
            ],
          )),
    );
  }

  imageContainer(XFile? image, index) {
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
              decoration: const BoxDecoration(
                  color: Colors.red, shape: BoxShape.circle),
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
                onPressed: () => onboardingCtrl.removeImage(index),
              ),
            ),
          ),
      ],
    );
  }
}
