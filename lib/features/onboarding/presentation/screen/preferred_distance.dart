import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/utils.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';
import 'package:icrave_mobile/utils/widgets/tooltip_painter.dart';

class PreferredDistanceScreen extends StatefulWidget {
  static const String path = "/preferreddistancescreen";

  @override
  State<PreferredDistanceScreen> createState() => _PreferredDistanceScreenState();
}

class _PreferredDistanceScreenState extends State<PreferredDistanceScreen> {
  OnboardingController authCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  OnboardingAppBar(
        hasBackButton: true,
        height: 140.h,
        headerText: "Preferred Distance                ",
        subText: "Enter your Preferred Distance. ",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          distanceSlider(context),
          CraveButton(onPressed: (){
            authCtrl.goToMyLocation();
          }, text: "Next")
        ],),
      ),
    );
  }

  distanceSlider(context) {
    return Center(
      child: Obx(() {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: CraveColors.dark_red,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: CraveColors.dark_red,
                overlayColor: CraveColors.white.withOpacity(0.9),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12,
                elevation: 4
                ),
                trackHeight: 6,
              ),
              child: Slider(
                value: authCtrl.sliderValue.value,
                min: 0,
                max: 200,
                divisions: 200,
                onChanged: (value) {
                  authCtrl.updateValue(value); // Update slider value
                },
              ),
            ),
            Positioned(
              top: -28, // Distance above the slider
              left: calculateTooltipPosition(
                context,
                authCtrl.sliderValue.value,
                min: 1,
                max: 200,
              ),
              child: Column(
                children: [
                CustomPaint(
                  painter: TooltipPainter(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: CraveColors.dark_red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${authCtrl.sliderValue.value.toInt()} km", // Tooltip text
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
                ],
              ),
            ),
          ],
        );
      }),
    );
  }


}
