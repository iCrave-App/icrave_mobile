import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/verify_email.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/data/user_data.dart';

class EmailAddressSettings extends StatefulWidget {
  const EmailAddressSettings({super.key});

  @override
  State<EmailAddressSettings> createState() => _EmailAddressSettingsState();
}

class _EmailAddressSettingsState extends State<EmailAddressSettings> {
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
    final userData = _userData ??
        (Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty());
    final bool verified = userData.isEmailVerified;

    return Scaffold(
      appBar: CraveAppBar(
        hasBackButton: true,
        title: 'Email Address Settings',
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            SizedBox(height: 48.h),
            _fieldContainer(userData, verified),
            SizedBox(height: 48.h),
            _updateButton(
              verified,
              () => Get.to(() => const VerifyEmail()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldContainer(UserData userData, bool verified) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 30.w, 16.h),
      color: const Color.fromRGBO(243, 243, 243, 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _fieldTitle(userData),
          verified ? _verifiedStatus() : _notVerifiedStatus(),
        ],
      ),
    );
  }

  Widget _fieldTitle(UserData userData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          userData.email,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }

  Widget _updateButton(bool verified, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 40.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(211, 47, 47, 1),
              Color.fromRGBO(138, 0, 0, 1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(5.r),
        ),
        alignment: Alignment.center,
        child: Text(
          verified ? 'Update Email Address' : 'Verify Email Address',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _verifiedStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(211, 47, 47, 1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
            color: Colors.white,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            'Verified',
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _notVerifiedStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            PhosphorIcons.sealWarning(),
            color: const Color.fromRGBO(211, 47, 47, 1),
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            'Not Verified',
            style: TextStyle(
              fontSize: 10.sp,
              color: const Color.fromRGBO(211, 47, 47, 1),
            ),
          ),
        ],
      ),
    );
  }
}
