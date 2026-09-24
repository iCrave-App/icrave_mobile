import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/change_location_sheet.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AdjustPreferenceScreen extends StatefulWidget {
  static const String path = "/adjustPreferenceScreen";

  const AdjustPreferenceScreen({super.key});

  @override
  State<AdjustPreferenceScreen> createState() => _AdjustPreferenceScreenState();
}

class _AdjustPreferenceScreenState extends State<AdjustPreferenceScreen> {
  final ForYouController forYouCtrl = Get.find<ForYouController>();

  late double _distance;
  late RangeValues _ageRange;
  late String _selectedGender;
  bool _isSaving = false;

  String _getUserAddress() {
    if (Get.isRegistered<UserData>()) {
      final user = Get.find<UserData>();
      final generic = LocationUtils.toGenericAddress(user.address);
      if (generic.isNotEmpty) return generic;
    }
    return 'Nearby';
  }

  @override
  void initState() {
    super.initState();
    _distance = forYouCtrl.preferredDistance.value;
    _ageRange = RangeValues(
      forYouCtrl.minAge.value.toDouble(),
      forYouCtrl.maxAge.value.toDouble(),
    );
    _selectedGender = forYouCtrl.genderPreference.value;
  }

  Future<void> _handleSave() async {
    setState(() {
      _isSaving = true;
    });

    forYouCtrl.preferredDistance.value = _distance;
    forYouCtrl.minAge.value = _ageRange.start.toInt();
    forYouCtrl.maxAge.value = _ageRange.end.toInt();
    forYouCtrl.genderPreference.value = _selectedGender;

    final success = await forYouCtrl.savePreferences(
      distance: _distance.toInt(),
      minAge: _ageRange.start.toInt(),
      maxAge: _ageRange.end.toInt(),
      gender: _selectedGender,
    );

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Get.back();
      Get.snackbar(
        "Preferences Updated",
        "Your Crave discovery feed has been updated.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: CraveColors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(
        hasBackButton: true,
        title: "Adjust Preferences",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Customise Your Crave Feed",
              style: CraveTextStyles.body1(context).copyWith(
                fontWeight: FontWeight.bold,
                color: CraveColors.black,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              "Adjust distance and age preferences to discover people who match your vibe.",
              style: CraveTextStyles.body3(context).copyWith(
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 20.h),

            // Discovery Location Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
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
                        "Discovery Location",
                        style: CraveTextStyles.body2(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          ChangeLocationSheet.show(context);
                          if (mounted) setState(() {});
                        },
                        child: Text(
                          "Change",
                          style: TextStyle(
                            color: CraveColors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  GestureDetector(
                    onTap: () async {
                      ChangeLocationSheet.show(context);
                      if (mounted) setState(() {});
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                            color: CraveColors.dark_red,
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _getUserAddress(),
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.grey.shade400,
                            size: 18.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Distance Preference Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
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
                        "Maximum Distance",
                        style: CraveTextStyles.body2(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${_distance.toInt()} km",
                        style: CraveTextStyles.body2(context).copyWith(
                          color: CraveColors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: CraveColors.red,
                      inactiveTrackColor: Colors.grey[200],
                      thumbColor: CraveColors.red,
                      trackHeight: 6,
                    ),
                    child: Slider(
                      value: _distance,
                      min: 1,
                      max: 200,
                      divisions: 199,
                      onChanged: (val) {
                        setState(() {
                          _distance = val;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Age Range Preference Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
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
                        "Age Range",
                        style: CraveTextStyles.body2(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${_ageRange.start.toInt()} - ${_ageRange.end.toInt()} yrs",
                        style: CraveTextStyles.body2(context).copyWith(
                          color: CraveColors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  RangeSlider(
                    values: _ageRange,
                    min: 18,
                    max: 99,
                    divisions: 81,
                    activeColor: CraveColors.red,
                    inactiveColor: Colors.grey[200],
                    onChanged: (values) {
                      setState(() {
                        _ageRange = values;
                      });
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Gender Preference Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Show Me",
                    style: CraveTextStyles.body2(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      _genderChip("ALL", "Everyone"),
                      SizedBox(width: 8.w),
                      _genderChip("FEMALE", "Women"),
                      SizedBox(width: 8.w),
                      _genderChip("MALE", "Men"),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 40.h),

            // Save Button
            CraveButton(
              onPressed: _isSaving ? () {} : _handleSave,
              text: _isSaving ? "Saving..." : "Apply Preferences",
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderChip(String value, String label) {
    final bool isSelected = _selectedGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedGender = value;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? CraveColors.red : Colors.grey[100],
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? CraveColors.red : Colors.grey[300]!,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13.sp,
            ),
          ),
        ),
      ),
    );
  }
}
