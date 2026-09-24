import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart' as pm;
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/adjust_preference_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/photo_verification_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/voice_bio_player_widget.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/record_voice_bio_sheet.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_app_bar.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserData userData = UserData.empty();
  bool _isRefreshing = false;

  final EditProfileController editProfileCtrl = Get.find<EditProfileController>();
  final SubscriptionController subscriptionCtrl = Get.find<SubscriptionController>();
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
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      if (editProfileCtrl.editProfileInterestList.value.interests.isEmpty) {
        editProfileCtrl.getEditProfileInterests();
      }
      if (Get.isRegistered<Api>()) {
        final res = await Get.find<Api>().dio.get(CraveEndpoints.userProfile);
        final data = res.data;
        if (data != null && data['data'] != null) {
          final updatedUser = UserData.fromJson(data['data']);
          await SecureStorageService().setStringValue(
            CraveConstants.userData,
            jsonEncode(updatedUser.toJson()),
          );
          if (Get.isRegistered<UserData>()) Get.delete<UserData>();
          Get.put<UserData>(updatedUser);
        }
      }
    } catch (_) {
      // Fallback: Read local storage
      final storage = SecureStorageService();
      final raw = await storage.getStringValue(CraveConstants.userData);
      if (raw.isNotEmpty) {
        try {
          final fresh = UserData.fromJson(jsonDecode(raw));
          if (Get.isRegistered<UserData>()) Get.delete<UserData>();
          Get.put<UserData>(fresh);
        } catch (_) {}
      }
    } finally {
      _isRefreshing = false;
      if (mounted) setState(() {});
    }
  }

  int _calculateAge(UserData user) {
    if (user.dob != null) {
      final now = DateTime.now();
      int age = now.year - user.dob!.year;
      if (now.month < user.dob!.month ||
          (now.month == user.dob!.month && now.day < user.dob!.day)) {
        age--;
      }
      return age;
    }
    return (user.age != null && user.age! > 0) ? user.age! : 24;
  }

  int _calculateProfileStrength(UserData user) {
    int score = 0;
    if (user.pictures.isNotEmpty) {
      score += (user.pictures.length >= 4 ? 30 : (user.pictures.length * 7.5).toInt());
    }
    if (user.bio != null && user.bio!.trim().isNotEmpty) {
      score += 20;
    }
    if (user.interests.isNotEmpty) {
      score += 20;
    }
    if (user.objective.isNotEmpty) {
      score += 15;
    }
    if (user.isVerified) {
      score += 15;
    }
    return score.clamp(10, 100);
  }

  void _previewMyProfile() {
    final match = pm.PotentialMatch(
      id: userData.id,
      matchUserId: userData.id,
      interestOverlap: userData.interests.length,
      matchScore: 1.0,
      questionCompatibility: 100,
      distance: 0,
      profile: pm.Profile(
        id: userData.id,
        firstName: userData.firstName,
        address: LocationUtils.toGenericAddress(userData.address).isNotEmpty
            ? LocationUtils.toGenericAddress(userData.address)
            : 'Nearby',
        pictures: userData.pictures
            .asMap()
            .entries
            .map((e) => pm.Picture(
                  url: e.value.url,
                  current: e.key == 0,
                  order: e.key,
                ))
            .toList(),
        agoraUsername: userData.agoraUsername ?? '',
        age: _calculateAge(userData),
        bio: userData.bio ?? 'No bio written yet.',
        isVerified: userData.isVerified,
        voiceBioUrl: userData.voiceBioUrl,
        voiceBioDuration: userData.voiceBioDuration,
        gender: userData.gender,
        objective: userData.objective,
        interests: userData.interests,
        physicalAppearance: userData.physicalAppearance,
        onboardingResponses: userData.onboardingResponses.map((e) => e.toJson()).toList(),
      ),
    );
    NavigationService().pushWithAnimUp(
      page: ProfileInfoScreen(
        potentialMatch: match,
        showActionDock: false,
        isSelf: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    userData =
        Get.isRegistered<UserData>() ? Get.find<UserData>() : UserData.empty();
    final profileStrength = _calculateProfileStrength(userData);
    final age = _calculateAge(userData);

    return Scaffold(
      appBar: CraveSettingsRoundedAppBar(
        "My Profile",
        subText: "Explore and Manage Your Personal Information",
      ),
      body: RefreshIndicator.adaptive(
        color: CraveColors.dark_red,
        onRefresh: _refreshProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(bottom: 40.h),
            child: Column(
              children: [
                SizedBox(height: 16.h),

                // 1. Hero Avatar with Strength Ring
                _buildAvatarSection(profileStrength),

                SizedBox(height: 16.h),

                // 2. Name, Age, Location & Status
                _buildUserHeadline(age),

                SizedBox(height: 20.h),

                // 3. Quick Action Hub (Edit, Preview, Preferences, Settings)
                _buildQuickActionHub(),

                SizedBox(height: 14.h),

                // 4. Verification Banner (if unverified)
                if (!userData.isVerified) _buildVerificationBanner(),

                // 5. Dynamic VIP Membership Card
                Obx(() => _buildMembershipCard()),

                SizedBox(height: 14.h),

                // Voice Bio
                _buildVoiceBioSection(),

                SizedBox(height: 14.h),

                // 6. About Me / Crave Card Overview
                _buildCraveCardDetails(),

                SizedBox(height: 14.h),

                // 7. VIP Features Tray (Blind Date & The Room)
                Obx(
                  () => subscriptionAccessCtrl.hasPaidAccess.value
                      ? _buildVipFeaturesTray()
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection(int profileStrength) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular progress ring
          SizedBox(
            width: 172.r,
            height: 172.r,
            child: CircularProgressIndicator(
              value: profileStrength / 100,
              strokeWidth: 4.5.r,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(CraveColors.dark_red),
            ),
          ),
          // Profile Avatar
          CircleAvatar(
            radius: 76.r,
            backgroundColor: Colors.grey.shade100,
            child: ClipOval(
              child: _buildProfileImage(userData),
            ),
          ),
          // Strength Percentage Pill
          Positioned(
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                gradient: const LinearGradient(
                  colors: [CraveColors.reddish_orange, CraveColors.dark_red],
                ),
                boxShadow: [
                  BoxShadow(
                    color: CraveColors.dark_red.withOpacity(0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                "$profileStrength% Complete",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ),
          // Edit Camera Floating Badge
          Positioned(
            right: 4.w,
            bottom: 12.h,
            child: GestureDetector(
              onTap: () async {
                await editProfileCtrl.loadEditProfile(userData.gender);
                Get.to(() => const EditProfileScreen());
              },
              child: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: CraveColors.dark_red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: PhosphorIcon(
                  PhosphorIcons.camera(PhosphorIconsStyle.bold),
                  color: Colors.white,
                  size: 14.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeadline(int age) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${userData.firstName}, $age',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (userData.isVerified) ...[
              SizedBox(width: 6.w),
              Icon(
                Icons.verified,
                color: const Color(0xFF00B2FF),
                size: 20.sp,
              ),
            ],
            SizedBox(width: 8.w),
            Container(
              width: 9.r,
              height: 9.r,
              decoration: const BoxDecoration(
                color: Color(0xFF22C55E),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
              color: Colors.grey.shade600,
              size: 14.sp,
            ),
            SizedBox(width: 4.w),
            Text(
              LocationUtils.toGenericAddress(userData.address).isNotEmpty
                  ? LocationUtils.toGenericAddress(userData.address)
                  : "Location set to nearby",
              style: TextStyle(
                fontSize: 12.5.sp,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          'Joined ${DateFormat('MMMM yyyy').format(userData.createdAt.toUtc().add(const Duration(hours: 1)))}',
          style: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w400,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionHub() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildActionItem(
              icon: PhosphorIcons.pencilSimple(PhosphorIconsStyle.bold),
              label: "Edit",
              onTap: () async {
                await editProfileCtrl.loadEditProfile(userData.gender);
                Get.to(() => const EditProfileScreen());
              },
            ),
            _buildActionItem(
              icon: PhosphorIcons.eye(PhosphorIconsStyle.bold),
              label: "Preview",
              onTap: _previewMyProfile,
            ),
            _buildActionItem(
              icon: PhosphorIcons.sliders(PhosphorIconsStyle.bold),
              label: "Filters",
              onTap: () => Get.to(() => const AdjustPreferenceScreen()),
            ),
            _buildActionItem(
              icon: PhosphorIcons.gearSix(PhosphorIconsStyle.bold),
              label: "Settings",
              onTap: () => Get.to(() => const AppSettingScreen()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: CraveColors.dark_red.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: PhosphorIcon(
              icon,
              color: CraveColors.dark_red,
              size: 20.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationBanner() {
    final isApproved = userData.isVerified || userData.verificationStatus == 'approved';
    final isPending = userData.verificationStatus == 'pending';
    final isRejected = userData.verificationStatus == 'rejected';

    final String title;
    final String subtitle;
    final IconData icon;
    final Color accentColor;

    if (isApproved) {
      title = "Photo Verified ✅";
      subtitle = "Your profile is verified with the official blue badge.";
      icon = Icons.verified;
      accentColor = const Color(0xFF00B2FF);
    } else if (isPending) {
      title = "Verification Under Review ⏳";
      subtitle = "We're reviewing your selfie. This usually takes under 24 hours.";
      icon = Icons.hourglass_top_rounded;
      accentColor = const Color(0xFFFFB800);
    } else if (isRejected) {
      title = "Verification Rejected ⚠️";
      subtitle = "Your selfie could not be verified. Tap to retake a photo.";
      icon = Icons.error_outline;
      accentColor = const Color(0xFFFF4D4F);
    } else {
      title = "Get Photo Verified 🛡️";
      subtitle = "Earn your blue badge and get up to 3x more matches!";
      icon = Icons.verified_user;
      accentColor = const Color(0xFF00B2FF);
    }

    return GestureDetector(
      onTap: () {
        if (isApproved) {
          showSuccess("Your account is already photo verified! 🛡️");
        } else if (isPending) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: const Color(0xFF1A1016),
              title: const Text("Verification in Review ⏳", style: TextStyle(color: Colors.white)),
              content: const Text(
                "Your verification selfie has been submitted and is currently being reviewed by our moderation team.",
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK", style: TextStyle(color: Color(0xFF00B2FF))),
                ),
              ],
            ),
          );
        } else {
          Get.to(() => const PhotoVerificationScreen())?.then((_) {
            _refreshProfile();
          });
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E1018), Color(0xFF140810)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: accentColor.withOpacity(0.5),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard() {
    final isVip = subscriptionAccessCtrl.hasPaidAccess.value;
    return GestureDetector(
      onTap: () async {
        try {
          final paywallResult = await RevenueCatUI.presentPaywall();
          if (paywallResult == PaywallResult.purchased) {
            await subscriptionAccessCtrl.refresh();
          }
        } catch (_) {
          showError("Unable to open membership store. Please try again.");
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isVip
                ? [const Color(0xFF2C1E0A), const Color(0xFF1A1205)]
                : [CraveColors.dark_red, const Color(0xFF5A0000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isVip ? const Color(0xFFF59E0B) : const Color(0xFFFF2A54),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isVip ? const Color(0xFFF59E0B) : CraveColors.dark_red)
                  .withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: PhosphorIcon(
                isVip
                    ? PhosphorIcons.crown(PhosphorIconsStyle.fill)
                    : PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
                color: isVip ? const Color(0xFFF59E0B) : Colors.white,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isVip ? "Crave VIP Member" : "Unlock Crave VIP",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: isVip ? const Color(0xFFF59E0B) : Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          isVip ? "ACTIVE" : "UPGRADE",
                          style: TextStyle(
                            color: isVip ? Colors.black : CraveColors.dark_red,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    isVip
                        ? "Unlimited likes, rewinds & priority matching active"
                        : "Unlimited likes, rewinds, and 3-min blind date audio",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildCraveCardDetails() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "About Me",
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await editProfileCtrl.loadEditProfile(userData.gender);
                  Get.to(() => const EditProfileScreen());
                },
                child: Text(
                  "Edit",
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: CraveColors.dark_red,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          // Bio
          Text(
            (userData.bio != null && userData.bio!.trim().isNotEmpty)
                ? userData.bio!
                : "No bio added yet. Tell potential cravers about yourself!",
            style: TextStyle(
              fontSize: 13.sp,
              color: (userData.bio != null && userData.bio!.trim().isNotEmpty)
                  ? Colors.black87
                  : Colors.black38,
              fontStyle: (userData.bio != null && userData.bio!.trim().isNotEmpty)
                  ? FontStyle.normal
                  : FontStyle.italic,
              height: 1.4,
            ),
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          SizedBox(height: 14.h),

          // Relationship Objective
          if (userData.objective.isNotEmpty) ...[
            Text(
              "Relationship Goal",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 6.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: CraveColors.dark_red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: CraveColors.dark_red.withOpacity(0.25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(
                    PhosphorIcons.heart(PhosphorIconsStyle.fill),
                    color: CraveColors.dark_red,
                    size: 14.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    userData.objective,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: CraveColors.dark_red,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
          ],

          // Interests
          Text(
            "Interests & Passions",
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 8.h),
          if (userData.interests.isNotEmpty)
            Obx(() {
              final interestList = editProfileCtrl.editProfileInterestList.value.interests;
              return Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: userData.interests.map((interest) {
                  String displayName = interest;
                  if (RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(interest)) {
                    final found = interestList.firstWhereOrNull((e) => e.id == interest);
                    if (found != null && found.name != null && found.name!.isNotEmpty) {
                      displayName = found.name!;
                    }
                  }
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              );
            })
          else
            GestureDetector(
              onTap: () async {
                await editProfileCtrl.loadEditProfile(userData.gender);
                Get.to(() => const EditProfileScreen());
              },
              child: Text(
                "+ Add your favorite passions and hobbies",
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: CraveColors.dark_red,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVipFeaturesTray() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => blindDateCtrl.blindDateNav(),
              child: _buildFeatureCard(
                imagePath: 'assets/images/blind_date_icon.png',
                label: 'Blind Date',
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: GestureDetector(
              onTap: () => NavigationService().push(page: RoomScreen.path),
              child: _buildFeatureCard(
                imagePath: 'assets/images/the_room_icon.png',
                label: 'The Room',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String imagePath,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 50.w,
            height: 35.h,
            child: Image.asset(imagePath, fit: BoxFit.contain),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage(UserData user) {
    if (user.pictures.isEmpty) {
      return _fallbackAvatar(size: 76.r);
    }

    final sanitized = _sanitizeUrl(user.pictures.first.url);
    if (sanitized == null) {
      return _fallbackAvatar(size: 76.r);
    }

    return CachedNetworkImage(
      imageUrl: sanitized,
      fit: BoxFit.cover,
      width: 152.r,
      height: 152.r,
      errorWidget: (_, __, ___) => _fallbackAvatar(size: 76.r),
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
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  Widget _buildVoiceBioSection() {
    final hasVoiceBio = userData.voiceBioUrl != null && userData.voiceBioUrl!.isNotEmpty;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      child: hasVoiceBio
          ? Column(
              children: [
                VoiceBioPlayerWidget(
                  audioUrl: userData.voiceBioUrl!,
                  durationSeconds: userData.voiceBioDuration,
                  isLightMode: false,
                  onDelete: _confirmDeleteVoiceBio,
                ),
                SizedBox(height: 6.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      RecordVoiceBioSheet.show(context, onSaved: (updated) {
                        setState(() {
                          userData = updated;
                        });
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(PhosphorIconsFill.microphone, size: 14.sp, color: const Color(0xFFFF2A54)),
                          SizedBox(width: 4.w),
                          Text(
                            "Re-record Voice Bio",
                            style: TextStyle(
                              color: const Color(0xFFFF2A54),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : GestureDetector(
              onTap: () {
                RecordVoiceBioSheet.show(context, onSaved: (updated) {
                  setState(() {
                    userData = updated;
                  });
                });
              },
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF26101D), Color(0xFF160A12)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: const Color(0xFFFF2A54).withOpacity(0.4),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF2A54).withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF2A54), Color(0xFFC71585)],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          PhosphorIconsFill.microphone,
                          color: Colors.white,
                          size: 22.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Add Voice Bio",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF2A54),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  "+15% BOOST",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            "Record a 30s voice clip so cravers can hear your vibe!",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14.sp),
                  ],
                ),
              ),
            ),
    );
  }

  void _confirmDeleteVoiceBio() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1019),
        title: const Text("Remove Voice Bio?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure you want to remove your voice bio? You can always record a new one anytime.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Keep", style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                final api = Get.find<Api>();
                await api.dio.delete(CraveEndpoints.voiceBio);

                final updated = userData.copyWith(voiceBioUrl: null, voiceBioDuration: 0);
                final storage = SecureStorageService();
                await storage.setStringValue(CraveConstants.userData, jsonEncode(updated.toJson()));

                if (Get.isRegistered<UserData>()) {
                  Get.delete<UserData>();
                }
                Get.put<UserData>(updated);

                setState(() {
                  userData = updated;
                });
                showSuccess("Voice bio removed.");
              } catch (e) {
                showError("Failed to remove voice bio: $e");
              }
            },
            child: const Text("Remove", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
