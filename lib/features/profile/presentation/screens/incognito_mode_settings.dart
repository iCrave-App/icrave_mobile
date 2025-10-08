import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation\controller\enhanced_settings_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class IncognitoModeSettings extends StatelessWidget {
  const IncognitoModeSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EnhancedSettingsController());
    
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Privacy Settings"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIncognitoSection(controller),
                SizedBox(height: 24.h),
                _buildVisibilitySection(controller),
                SizedBox(height: 40.h),
                _buildSaveButton(controller),
              ],
            ),
          )
      ),
    );
  }

  Widget _buildIncognitoSection(EnhancedSettingsController controller) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.eyeSlash(),
                color: Colors.red,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Incognito Mode',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Browse profiles without being seen. Your profile won\'t appear in the discovery feed.',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Enable Incognito Mode',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.black87,
                ),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: controller.incognitoMode.value,
                  onChanged: (value) {
                    controller.incognitoMode.value = value;
                  },
                  activeColor: Colors.red,
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildVisibilitySection(EnhancedSettingsController controller) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.eye(),
                color: Colors.red,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Profile Visibility',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Obx(() => Column(
            children: [
              _buildToggleOption(
                controller,
                'Show Online Status',
                'Let others see when you\'re online',
                controller.showOnline.value,
                (value) => controller.showOnline.value = value,
              ),
              SizedBox(height: 12.h),
              _buildToggleOption(
                controller,
                'Show Distance',
                'Display your distance to other users',
                controller.showDistance.value,
                (value) => controller.showDistance.value = value,
              ),
              SizedBox(height: 12.h),
              _buildToggleOption(
                controller,
                'Show Age',
                'Display your age on your profile',
                controller.showAge.value,
                (value) => controller.showAge.value = value,
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildToggleOption(
    EnhancedSettingsController controller,
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(EnhancedSettingsController controller) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: () => controller.updatePrivacySettings(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text(
          'Save Changes',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}