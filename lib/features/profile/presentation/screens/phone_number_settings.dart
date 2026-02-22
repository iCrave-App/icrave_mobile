import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/instance_manager.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/verify_phone_number.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/data/user_data.dart';

class PhoneNumberSettings extends StatefulWidget {
  const PhoneNumberSettings({super.key});

  @override
  State<PhoneNumberSettings> createState() => _PhoneNumberSettingsState();
}

class _PhoneNumberSettingsState extends State<PhoneNumberSettings> {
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
    bool verified = true;
    final userData = _userData ??
        (Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty());

    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Phone Number Settings"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            SizedBox(
              height: 48.h,
            ),
            fieldContainer(verified, userData),
            SizedBox(
              height: 48.h,
            ),
            // updateButton(verified, () {
            //   Get.to(VerifyPhoneNumber());
            // })
          ],
        ),
      ),
    );
  }

  Widget fieldContainer(bool verified, UserData userData) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 30.w, 16.h),
      color: Color.fromRGBO(243, 243, 243, 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          fieldTitle(userData),
          verified ? verifiedStatus() : notVerifiedStatus()
        ],
      ),
    );
  }

  Widget fieldTitle(UserData userData) {
    final phoneText =
        userData.phoneNumber.isNotEmpty ? "+${userData.phoneNumber}" : "";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Phone Number",
          style: TextStyle(fontWeight: FontWeight.w400, fontSize: 14.sp),
        ),
        SizedBox(
          height: 8.h,
        ),
        Text(
          phoneText,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14.sp),
        ),
      ],
    );
  }
}

Widget updateButton(bool verified, VoidCallback onTap) {
  return Container(
    //width: 144.w,
    //height: double.infinity,
    color: const Color.fromRGBO(243, 243, 243, 1),
    alignment: Alignment.center,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        //width: 96.w,
        height: 40.h, // Fixed height of the button container
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(211, 47, 47, 1),
              Color.fromRGBO(138, 0, 0, 1)
            ], // Your gradient colors
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Center(
          child: Text(
            verified ? "Update Phone Number" : "Verify Phone Number",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget verifiedStatus() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: Color.fromRGBO(211, 47, 47, 1),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
            color: Colors.white, size: 12),
        SizedBox(width: 4),
        Text(
          "Verified",
          style: TextStyle(fontSize: 10.sp, color: Colors.white),
        ),
      ],
    ),
  );
}

Widget notVerifiedStatus() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(PhosphorIcons.sealWarning(),
            color: Color.fromRGBO(211, 47, 47, 1), size: 12),
        SizedBox(width: 4),
        Text(
          "Not Verified",
          style:
              TextStyle(fontSize: 10.sp, color: Color.fromRGBO(211, 47, 47, 1)),
        ),
      ],
    ),
  );
}
