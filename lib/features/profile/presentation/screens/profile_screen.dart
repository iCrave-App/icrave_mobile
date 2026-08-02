import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:intl/intl.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_app_bar.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

import 'package:image_picker/image_picker.dart';

import '../../../blind_date/presentation/controllers/blind_date_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserData userData = UserData.empty();
  bool _loadedImages = false;
  EditProfileController editProfileCtrl = Get.find<EditProfileController>();
  SubscriptionController subscriptionCtrl = Get.find<SubscriptionController>();
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();

  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshProfile();
    });
  }

  Future<void> _refreshProfile() async {
    final storage = SecureStorageService();
    final raw = await storage.getStringValue(CraveConstants.userData);
    if (raw.isNotEmpty) {
      try {
        final fresh = UserData.fromJson(jsonDecode(raw));
        if (Get.isRegistered<UserData>()) Get.delete<UserData>();
        Get.put<UserData>(fresh);
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    userData =
        Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty();

    if (!_loadedImages && userData.pictures.isNotEmpty) {
      _loadedImages = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final pictureUrls = userData.pictures.map((pic) => pic.url).toList();
        editProfileCtrl.loadImagesFromUrls(pictureUrls, editProfileCtrl.images);
      });
    }
    return Scaffold(
      appBar: CraveSettingsRoundedAppBar(
        "My Profile",
        subText: "Explore and Manage Your Personal Information",
      ),
      // backgroundColor: Colors.grey[200],
      body: RefreshIndicator.adaptive(
        onRefresh: _refreshProfile,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(bottom: 30.h),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 28.w, vertical: 28.h),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Profile Picture with Completion Indicator
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          CircleAvatar(
                            radius: 90.r,
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: _buildProfileImage(userData),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                gradient: const LinearGradient(
                                  colors: [
                                    CraveColors.reddish_orange,
                                    CraveColors.dark_red
                                  ],
                                ),
                              ),
                              child: Text(
                                userData.hasCompletedProfile
                                    ? "Profile Complete"
                                    : "Profile Incomplete",
                                style: CraveTextStyles.body1(context).copyWith(
                                  color: CraveColors.white,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      // Name & Age
                      // Text(
                      //   "${userData.firstName},",
                      //   style: CraveTextStyles.title1(context),
                      // ),

                      nameAge(userData),

                      SizedBox(height: 24.h),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          iconOptions(
                            SvgPicture.asset(
                              'assets/svgs/settings_icon.svg',
                              height: 32.h,
                              width: 32.w,
                            ),
                            () {
                              Get.to(AppSettingScreen());
                            },
                            'Settings',
                          ),
                          SizedBox(
                            width: 30.w,
                          ),
                          iconOptions(
                            SvgPicture.asset(
                              'assets/svgs/edit.svg',
                              height: 32.h,
                              width: 32.w,
                            ),
                            () async {
                              // showLoading();
                              await editProfileCtrl
                                  .loadEditProfile(userData.gender);
                              // NavigationService().pop();
                              Get.to(EditProfileScreen());
                            },
                            'Edit Profile',
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              _buildLivelinessVerificationCard(),
              SizedBox(height: 20.h),
              // TODO: re-enable on iOS once App Store IAP products are approved
              if (Platform.isAndroid)
                upgradePlan(() async {
                  try {
                    final paywallResult = await RevenueCatUI.presentPaywall();
                    if (paywallResult == PaywallResult.purchased) {
                      await subscriptionAccessCtrl.refresh();
                    }
                  } catch (e) {
                    print("❌ Paywall error: $e");
                    if (e is PurchasesError) {
                      print("❌ RC error code: ${e.code}");
                      print("❌ RC underlying: ${e.underlyingErrorMessage}");
                    }
                    showError("Unable to open paywall. Please try again.");
                  }
                }),
              SizedBox(height: 12.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60.0),
                child: Obx(
                  () => subscriptionAccessCtrl.hasPaidAccess.value
                      ? SizedBox(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  blindDateCtrl.blindDateNav();
                                },
                                child: extrasIcon(
                                    'assets/images/blind_date_icon.png',
                                    'Blind Date'),
                              ),
                              InkWell(
                                onTap: () {
                                  NavigationService()
                                      .push(page: RoomScreen.path);
                                },
                                child: extrasIcon(
                                    'assets/images/the_room_icon.png',
                                    'The Room'),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              SizedBox(height: 17.h),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(UserData userData) {
    if (userData.pictures.isEmpty) {
      return _fallbackAvatar(size: 90.r);
    }

    final sanitized = _sanitizeUrl(userData.pictures.first.url);
    if (sanitized == null) {
      return _fallbackAvatar(size: 90.r);
    }

    return CachedNetworkImage(
      imageUrl: sanitized,
      fit: BoxFit.cover,
      width: 180.r,
      height: 180.r,
      errorWidget: (_, __, ___) => _fallbackAvatar(size: 90.r),
    );
  }

  Widget _fallbackAvatar({required double size}) {
    return Container(
      width: size * 2,
      height: size * 2,
      color: CraveColors.dark_red.withOpacity(0.1),
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: size,
        color: CraveColors.dark_red.withOpacity(0.6),
      ),
    );
  }

  String? _sanitizeUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  Widget extrasIcon(
    String imagePath,
    String label,
  ) {
    return Card(
      elevation: 1,
      color: Color.fromRGBO(255, 255, 255, 1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: SizedBox(
        //width: 86.w,
        height: 77.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 62.w,
                height: 39.h,
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                label,
                style: TextStyle(fontSize: 12.sp),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget nameAge(UserData userData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${userData.firstName}, ${userData.dob != null ? DateTime.now().year - userData.dob!.year : (userData.age! > 0 ? userData.age : '')}',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (userData.isVerified || userData.verificationStatus == 'approved') ...[
              SizedBox(width: 6.w),
              Icon(
                Icons.verified,
                color: Colors.blue,
                size: 20.sp,
              ),
            ],
          ],
        ),
        if (userData.isVerified || userData.verificationStatus == 'approved') ...[
          SizedBox(height: 4.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user, color: Colors.blue, size: 14.sp),
              SizedBox(width: 4.w),
              Text(
                "Photo Verified",
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: 4.h),
        Text(
          'Joined ${DateFormat('dd-MM-yyyy').format(userData.createdAt.toUtc().add(const Duration(hours: 1)))}',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
            color: Colors.red.shade700,
          ),
        ),
      ],
    );
  }

  Widget iconOptions(
    Widget icon,
    VoidCallback onTap,
    String label,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              // color: isFilled ? CraveColors.dark_red : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: CraveColors.dark_red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivelinessVerificationCard() {
    if (userData.isVerified || userData.verificationStatus == 'approved') {
      return const SizedBox.shrink();
    }

    String title = "Verify Your Account";
    String description = "Get a verified badge by snapping a quick selfie to show you're real.";
    Color cardColor = Colors.blue.shade50;
    Color borderColor = Colors.blue.shade200;
    IconData icon = Icons.verified_user_outlined;
    Color themeColor = Colors.blue.shade700;
    String buttonText = "Verify Liveliness";
    bool showButton = true;

    if (userData.verificationStatus == 'pending') {
      title = "Verification Under Review";
      description = "Admin is currently reviewing your uploaded photo. We'll notify you soon.";
      cardColor = Colors.amber.shade50;
      borderColor = Colors.amber.shade200;
      icon = Icons.hourglass_empty;
      themeColor = Colors.amber.shade700;
      showButton = false;
    } else if (userData.verificationStatus == 'rejected') {
      int attemptsLeft = 2 - userData.verificationRejectionCount;
      title = "Verification Rejected";
      description = "Your photo verification was rejected by admin. Please snap a clearer photo. Attempts remaining: $attemptsLeft/2.\n(Caution: 2 rejections will result in account suspension).";
      cardColor = Colors.red.shade50;
      borderColor = Colors.red.shade200;
      icon = Icons.error_outline;
      themeColor = Colors.red.shade700;
      buttonText = "Re-Upload Selfie";
      showButton = true;
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: themeColor, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            description,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.black87,
            ),
          ),
          if (showButton) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 40.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                icon: const Icon(Icons.camera_alt),
                label: Text(
                  buttonText,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                onPressed: _startLivelinessVerificationFlow,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _startLivelinessVerificationFlow() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? file = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (file == null) return;

      bool success = await editProfileCtrl.uploadVerificationSelfie(file);
      if (success) {
        _refreshProfile();
      }
    } catch (e) {
      showError("Failed to open camera: $e");
    }
  }
}

Widget upgradePlan(VoidCallback onTap,
    {String tierBackgroundImage = 'assets/images/gold_bg.jpg',
    String tierTitle = 'Gold Tier'}) {
  return GestureDetector(
    onTap: onTap,
    child: SizedBox(
      height: 120.h,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                      tierBackgroundImage), // Replace with actual asset
                  fit: BoxFit.cover,
                ),
                // borderRadius: BorderRadius.only(
                //   topLeft: Radius.circular(12),
                //   bottomLeft: Radius.circular(12),
                // ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tierTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Basic features, no cost',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check,
                            color: Color.fromRGBO(211, 47, 47, 1), size: 12),
                        SizedBox(width: 4),
                        Text(
                          'Active',
                          style: TextStyle(
                              fontSize: 10.sp,
                              color: Color.fromRGBO(211, 47, 47, 1)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 144.w,
            height: double.infinity,
            color: const Color.fromRGBO(243, 243, 243, 1),
            alignment: Alignment.center,
            child: Container(
              width: 96.w,
              height: 30.h, // Fixed height of the button container
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromRGBO(211, 47, 47, 1),
                    Color.fromRGBO(138, 0, 0, 1)
                  ], // Your gradient colors
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                  child: Text(
                'Upgrade',
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              )),
            ),
          ),
        ],
      ),
    ),
  );
}
