import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation\controller\enhanced_settings_controller.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class SearchSettings extends StatelessWidget {
  const SearchSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EnhancedSettingsController());
    
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Search Settings"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAgeRangeSection(controller),
                SizedBox(height: 24.h),
                _buildDistanceSection(controller),
                SizedBox(height: 24.h),
                _buildInterestedInSection(controller),
                SizedBox(height: 40.h),
                _buildSaveButton(controller),
              ],
            ),
          )
      ),
    );
  }

  Widget _buildAgeRangeSection(EnhancedSettingsController controller) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Age Range',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => RangeSlider(
            values: RangeValues(
              controller.minAge.value.toDouble(),
              controller.maxAge.value.toDouble(),
            ),
            min: 18,
            max: 100,
            divisions: 82,
            activeColor: Colors.red,
            inactiveColor: Colors.red.withOpacity(0.3),
            labels: RangeLabels(
              controller.minAge.value.toString(),
              controller.maxAge.value.toString(),
            ),
            onChanged: (RangeValues values) {
              controller.minAge.value = values.start.round();
              controller.maxAge.value = values.end.round();
            },
          )),
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Min: ${controller.minAge.value}'),
              Text('Max: ${controller.maxAge.value}'),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildDistanceSection(EnhancedSettingsController controller) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Maximum Distance',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => Slider(
            value: controller.searchRadius.value.toDouble(),
            min: 1,
            max: 100,
            divisions: 99,
            activeColor: Colors.red,
            inactiveColor: Colors.red.withOpacity(0.3),
            label: '${controller.searchRadius.value} km',
            onChanged: (double value) {
              controller.searchRadius.value = value.round();
            },
          )),
          Obx(() => Text(
            '${controller.searchRadius.value} km',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black54,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildInterestedInSection(EnhancedSettingsController controller) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Interested In',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => Column(
            children: [
              _buildGenderOption(controller, 'male', 'Men'),
              SizedBox(height: 8.h),
              _buildGenderOption(controller, 'female', 'Women'),
              SizedBox(height: 8.h),
              _buildGenderOption(controller, 'other', 'Other'),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildGenderOption(EnhancedSettingsController controller, String value, String label) {
    return GestureDetector(
      onTap: () => controller.toggleInterestedIn(value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: controller.interestedIn.contains(value) 
            ? Colors.red.withOpacity(0.1)
            : Colors.white,
          border: Border.all(
            color: controller.interestedIn.contains(value) 
              ? Colors.red 
              : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Icon(
              controller.interestedIn.contains(value) 
                ? Icons.check_circle 
                : Icons.circle_outlined,
              color: controller.interestedIn.contains(value) 
                ? Colors.red 
                : Colors.grey,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: controller.interestedIn.contains(value) 
                  ? Colors.red 
                  : Colors.black87,
                fontWeight: controller.interestedIn.contains(value) 
                  ? FontWeight.w600 
                  : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(EnhancedSettingsController controller) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: () => controller.updateSearchSettings(),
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