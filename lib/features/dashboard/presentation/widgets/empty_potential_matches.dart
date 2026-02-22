import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../profile/presentation/controller/edit_profile_controller.dart';
import '../../../profile/presentation/screens/edit_profile_screen.dart';

class ICraveEmptyState extends StatefulWidget {
  final String message;
  final String subMessage;
  final double width;
  final double height;
  final bool showButton;

  const ICraveEmptyState({
    super.key,
    required this.message,
    this.showButton=false,
     this.width=80,
     this.height=80,
    this.subMessage = "It looks like we couldn't find any cravers. Don't worry, just tweak your preferences and try again!",
  });

  @override
  State<ICraveEmptyState> createState() => _ICraveEmptyStateState();
}

class _ICraveEmptyStateState extends State<ICraveEmptyState> {
  late final UserData userData;
  late final EditProfileController editProfileCtrl;

  @override
  void initState() {
    super.initState();
    userData = Get.isRegistered<UserData>()
        ? Get.find<UserData>()
        : UserData.empty();
    editProfileCtrl = Get.find<EditProfileController>();
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset("assets/images/empty_state_img.png",
            width: widget.width,
            height: widget.height,
          ),
           SizedBox(height: 16.h),
          Text(
            widget.message,
            style: CraveTextStyles.body2(context).copyWith(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
           SizedBox(height: 8.h),
          Text(
            widget.subMessage,
            style: CraveTextStyles.caption1(context).copyWith(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),

          if(widget.showButton)
            Column(
              children: [
                SizedBox(height: 18.h),
                CraveButton(onPressed: ()async{
     // showLoading();
                              await editProfileCtrl
                                  .loadEditProfile(userData.gender);
                              // NavigationService().pop();
                              Get.to(EditProfileScreen());

                }, text: "Adjust Preferences"),
              ],
            )
        ],
      ),
    );
  }
}
