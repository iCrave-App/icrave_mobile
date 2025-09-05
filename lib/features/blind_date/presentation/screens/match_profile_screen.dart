import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../../utils/widgets/text_button.dart';
import '../controllers/blind_date_controller.dart';
import 'blind_date_accepted.dart';

class MatchProfileScreen extends StatefulWidget {
  static const String path = "/matchProfile";
  const MatchProfileScreen({super.key});

  @override
  State<MatchProfileScreen> createState() => _MatchProfileScreenState();
}

class _MatchProfileScreenState extends State<MatchProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

  final NotificationsController notificationsController =
      Get.find<NotificationsController>();

  initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward();

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var avatarImg = blindDateCtrl.matchUserProfile.value?.pictures != null &&
            blindDateCtrl.matchUserProfile.value!.pictures.isNotEmpty
        ? blindDateCtrl.matchUserProfile.value!.pictures.first.url
        : "";
    return Scaffold(
      backgroundColor: CraveColors.black,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Image.asset(
                  "${CraveConstants.baseImg}/date_matched.png",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [
                  0.0001,
                  0.2768,
                  0.4304,
                  0.6388,
                  0.7921,
                ],
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color.fromRGBO(22, 22, 22, 0.8),
                  Color(0xFF161616),
                  Color(0xFF161616),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // header(),
                  avatarImg != ""
                      ? Container(
                          height: 200,
                          width: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 3),
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                fit: BoxFit.cover,
                                image: NetworkImage(avatarImg),
                              ),
                            ),
                          ),
                        )
                      : SizedBox.shrink(),
                  SizedBox(height: 12.h),
                  Text(
                    "${blindDateCtrl.matchUserProfile.value?.firstName.capitalizeFirst} felt a spark with You.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: CraveColors.red,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                      fontSize: 24.r,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "${blindDateCtrl.matchUserProfile.value?.firstName} thinks you’re something special. Ready to say yes to a blind date?",
                      style: CraveTextStyles.body3(context).copyWith(
                        color: CraveColors.white,
                        fontWeight: FontWeight.w400,
                        decoration: TextDecoration.none,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 100.h),
                  CraveButton(
                    onPressed: () async {
                      if (await blindDateCtrl.acceptDateMatch(
                              id: notificationsController.dateId?.value ??
                                  "") ==
                          true) {
                        showDialog(
                          context: context,
                          barrierDismissible: true,
                          builder: (context) => Padding(
                            padding: const EdgeInsets.only(top: 200.0),
                            child: const MatchProfileScreenPopup(),
                          ),
                        );
                      }
                    },
                    text: "Yes, Please",
                  ),
                  SizedBox(height: 12.h),
                  CraveTextButton(
                    onPressed: () async {
                      await blindDateCtrl.declineDateMatch(
                          id: notificationsController.dateId?.value ?? "");
                      NavigationService().pop();
                    },
                    text: "No, not Interested",
                  ),
                  SizedBox(height: 50.h),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class MatchProfileScreenPopup extends StatefulWidget {
  const MatchProfileScreenPopup({super.key});

  @override
  State<MatchProfileScreenPopup> createState() =>
      _MatchProfileScreenPopupState();
}

class _MatchProfileScreenPopupState extends State<MatchProfileScreenPopup> {
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PhosphorIcon(
                        PhosphorIcons.warningOctagon(PhosphorIconsStyle.fill),
                        color: CraveColors.dark_red,
                        size: 18,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Are you ready to take a chance on a blind date with ${blindDateCtrl.matchUserProfile.value?.firstName.capitalizeFirst ?? 'your match'}?",
                          style: CraveTextStyles.body2(context).copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            fontFamily: "Barlow",
                            color: CraveColors.dark_red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    "This could be the beginning of something unforgettable.",
                    style: CraveTextStyles.body2(context).copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: CraveColors.black,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'By saying "Yes," you confirm that you\'ve read and agreed to our Terms and Conditions, and understand how your information will be used to create the best blind date experience possible.',
                    style: CraveTextStyles.body2(context).copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: CraveColors.black,
                    ),
                  ),
                  SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        NavigationService().pop();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        "Back",
                        style: CraveTextStyles.body2(context).copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: CraveColors.dark_red,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  NavigationService().pop();
                  NavigationService().pop();
                  NavigationService().push(page: BlindDateAccepted.path);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: CraveColors.dark_red,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Yes, please",
                  style: CraveTextStyles.body2(context).copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
