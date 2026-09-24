import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class PhotoVerificationScreen extends StatefulWidget {
  static const String path = "/photoVerificationScreen";

  const PhotoVerificationScreen({super.key});

  @override
  State<PhotoVerificationScreen> createState() => _PhotoVerificationScreenState();
}

class _PhotoVerificationScreenState extends State<PhotoVerificationScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _capturedSelfie;
  bool _isUploading = false;

  Future<void> _captureSelfie() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
        maxWidth: 1080,
        maxHeight: 1080,
      );

      if (photo != null) {
        setState(() {
          _capturedSelfie = File(photo.path);
        });
      }
    } catch (e) {
      showError("Unable to access front camera. Please check camera permissions.");
    }
  }

  Future<void> _submitVerification() async {
    if (_capturedSelfie == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final profileService = Get.find<ProfileService>();
      final ApiResponse res = await profileService.uploadVerificationSelfie(_capturedSelfie!);

      if (res.isSuccess) {
        // Update UserData locally to pending
        if (Get.isRegistered<UserData>()) {
          final currentUser = Get.find<UserData>();
          final updatedUser = currentUser.copyWith(
            verificationStatus: 'pending',
          );
          Get.delete<UserData>();
          Get.put<UserData>(updatedUser);

          await SecureStorageService().setStringValue(
            CraveConstants.userData,
            jsonEncode(updatedUser.toJson()),
          );
        }

        if (mounted) {
          _showSuccessDialog();
        }
      } else {
        showError(res.message ?? "Verification upload failed. Please try again.");
      }
    } catch (e) {
      showError("An error occurred while uploading your verification selfie: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1016),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: const Color(0xFF00B2FF).withOpacity(0.5), width: 1.2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: const Color(0xFF00B2FF).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.verified, color: const Color(0xFF00B2FF), size: 48.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              "Selfie Submitted! 🎉",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            Text(
              "Our moderation team is reviewing your selfie. Once approved, your blue checkmark badge will be displayed across your profile!",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.5.sp,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Return to profile
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B2FF),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: Text(
                  "Done",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F090D),
      appBar: CraveAppBar(
        title: "Photo Verification",
        hasBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: _capturedSelfie == null
              ? _buildInstructionView()
              : _buildPreviewView(),
        ),
      ),
    );
  }

  Widget _buildInstructionView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 12.h),

        // Glowing Shield Header
        Center(
          child: Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00B2FF).withOpacity(0.25),
                  const Color(0xFF0055FF).withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: const Color(0xFF00B2FF).withOpacity(0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00B2FF).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.verified_user_rounded,
                color: const Color(0xFF00B2FF),
                size: 50.sp,
              ),
            ),
          ),
        ),

        SizedBox(height: 20.h),

        Text(
          "Get Photo Verified",
          style: CraveTextStyles.title1(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),

        SizedBox(height: 8.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "Confirm you're the real person in your photos. Verified accounts enjoy higher trust and up to 3x more match connections!",
            style: CraveTextStyles.body2(context).copyWith(
              color: Colors.white70,
              fontSize: 13.sp,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        SizedBox(height: 28.h),

        // 3 Simple Guidelines Card
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1016),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              _buildGuidelineRow(
                icon: Icons.face_retouching_natural,
                title: "Face Clearly Visible",
                desc: "Remove sunglasses, masks, or hats. Look straight into the front camera.",
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Divider(color: Colors.white10, height: 1),
              ),
              _buildGuidelineRow(
                icon: Icons.wb_sunny_outlined,
                title: "Good Natural Lighting",
                desc: "Ensure your room or outdoor light clearly illuminates your facial features.",
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Divider(color: Colors.white10, height: 1),
              ),
              _buildGuidelineRow(
                icon: Icons.photo_library_outlined,
                title: "Matches Profile Photos",
                desc: "Our review team will compare your selfie against your existing pictures.",
              ),
            ],
          ),
        ),

        SizedBox(height: 36.h),

        // Snap Button
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton(
            onPressed: _captureSelfie,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00B2FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26.r),
              ),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  "Take Verification Selfie 📸",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 16.h),

        Text(
          "🔒 Your selfie is strictly used for identity verification and will never be shown on your public profile.",
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11.sp,
            height: 1.35,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildGuidelineRow({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: const Color(0xFF00B2FF).withOpacity(0.12),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: const Color(0xFF00B2FF), size: 20.sp),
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
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                desc,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 11.5.sp,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 10.h),

        Text(
          "Review Your Selfie",
          style: CraveTextStyles.title1(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),

        SizedBox(height: 6.h),

        Text(
          "Is your face clear, centered, and well-lit?",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13.sp,
          ),
        ),

        SizedBox(height: 24.h),

        // Framed Preview Box
        Center(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 250.w,
                height: 310.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: const Color(0xFF00B2FF),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00B2FF).withOpacity(0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21.r),
                  child: Image.file(
                    _capturedSelfie!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Shield Badge Overlay at bottom of photo
              Transform.translate(
                offset: Offset(0, 16.h),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF140B10),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFF00B2FF),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: const Color(0xFF00B2FF), size: 16.sp),
                      SizedBox(width: 6.w),
                      Text(
                        "Selfie Captured",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 44.h),

        // Action Buttons: Retake or Submit
        Row(
          children: [
            // Retake
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: _isUploading ? null : _captureSelfie,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh, size: 18.sp, color: Colors.white70),
                    SizedBox(width: 6.w),
                    Text(
                      "Retake",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),

            // Submit
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B2FF),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  elevation: 4,
                ),
                child: _isUploading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline, size: 18.sp, color: Colors.white),
                          SizedBox(width: 6.w),
                          Text(
                            "Submit Verification",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),
      ],
    );
  }
}
