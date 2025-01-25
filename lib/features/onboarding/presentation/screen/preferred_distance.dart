import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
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
            authCtrl.goToEducationBg();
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
                activeTrackColor: CraveColors.reddish_orange,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: CraveColors.reddish_orange,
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
              left: _calculateTooltipPosition(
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
                      color: CraveColors.reddish_orange,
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

  double _calculateTooltipPosition(
      BuildContext context,
      double value, {
        required double min,
        required double max,
      }) {
    // Get the screen width
    double screenWidth = MediaQuery.of(context).size.width;

    // Get the slider's width (90% of the screen width as an example)
    double sliderWidth = screenWidth * 0.64;

    // Map the slider value (min to max) to a position within the slider width
    double relativePosition = (value - min) / (max - min);

    // Calculate the absolute position within the slider
    double tooltipPosition = relativePosition * sliderWidth;

    // Add padding to ensure the tooltip stays within the screen bounds
    const double padding = 16;
    return tooltipPosition + padding;
  }
}
