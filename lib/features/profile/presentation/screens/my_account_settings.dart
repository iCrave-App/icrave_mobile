import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/settings_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/email_address_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/language.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/phone_number_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/data/user_data.dart';

class MyAccountSettings extends StatefulWidget {
  const MyAccountSettings({super.key});

  @override
  State<MyAccountSettings> createState() => _MyAccountSettingsState();
}

class _MyAccountSettingsState extends State<MyAccountSettings> {
  final SecureStorageService _secureStorageService = SecureStorageService();
  UserData? _userData;

  @override
  void initState() {
    super.initState();
    _refreshUserData();
  }

  Future<void> _refreshUserData() async {
    final jsonStr =
        await _secureStorageService.getStringValue(CraveConstants.userData);
    if (jsonStr.isEmpty) {
      return;
    }

    final user = UserData.fromJson(jsonDecode(jsonStr));
    if (!mounted) return;

    setState(() {
      _userData = user;
    });

    if (Get.isRegistered<UserData>()) {
      Get.delete<UserData>();
    }
    Get.put<UserData>(user);
  }

  @override
  Widget build(BuildContext context) {
    final settingsCtrl = Get.find<SettingsController>();
    final userData = _userData ??
        (Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty());
    final phoneText =
        userData.phoneNumber.isNotEmpty ? "+${userData.phoneNumber}" : "";

    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "My Account Settings"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            SizedBox(
              height: 48.h,
            ),
            settingsField("Phone Number", phoneText,
                const PhoneNumberSettings()),
            SizedBox(
              height: 12.h,
            ),
            settingsField("Email Address", "${userData.email}",
                const EmailAddressSettings()),
            SizedBox(
              height: 12.h,
            ),
            settingsField("Language", "English", const Language()),
            SizedBox(
              height: 64.h,
            ),
            redOutlinedButton("Delete Account", () {
              // Enable blur before showing the dialog
              settingsCtrl.isBlurred.value = true;

              Get.generalDialog(
                barrierDismissible: false,
                barrierColor: Colors.transparent, // So blur can show through
                pageBuilder: (context, animation, secondaryAnimation) {
                  return Obx(() => Stack(
                        children: [
                          // Blur effect if enabled
                          if (settingsCtrl.isBlurred.value)
                            BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                              child: Container(
                                  //  color: Colors.black.withOpacity(
                                  //   0.2)
                                  ), // Light black tint
                            ),

                          // The dialog itself
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: DeleteAccountDialog(onCancel: () {
                                settingsCtrl.isBlurred.value = false;
                                Get.back();
                              }, onConfirm: () async {
                                // Your delete logic
                                settingsCtrl.isBlurred.value = false;
                                // Get.back();
                                await settingsCtrl.deleteUserAccount();
                              }),
                            ),
                          )
                        ],
                      ));
                },
                transitionDuration: const Duration(milliseconds: 300),
                transitionBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1), // Start from bottom
                      end: const Offset(0, 0.2),
                    ).animate(animation),
                    child: child,
                  );
                },
              );
            })
          ],
        ),
      ),
    );
  }

  Widget settingsField(String fieldText, String value, var nextScreen) {
    return GestureDetector(
      onTap: () {
        Get.to(nextScreen);
      },
      child: Container(
        padding: EdgeInsets.fromLTRB(12, 16, 24, 16),
        color: Color.fromRGBO(243, 243, 243, 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                fieldText,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                  color: const Color.fromRGBO(22, 22, 22, 0.87),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              flex: 3,
              child: textWithTrailingIcon(value),
            ),
          ],
        ),
      ),
    );
  }

  Widget textWithTrailingIcon(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min, // Adjusts to content size
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 8.w), // Space between text and icon
        Icon(
          PhosphorIcons.caretRight(),
          color: Colors.red,
          size: 16.sp,
        ),
      ],
    );
  }
}
