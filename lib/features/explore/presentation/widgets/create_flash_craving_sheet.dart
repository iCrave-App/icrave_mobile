import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/explore/presentation/controllers/flash_cravings_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CreateFlashCravingBottomSheet extends StatefulWidget {
  const CreateFlashCravingBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateFlashCravingBottomSheet(),
    );
  }

  @override
  State<CreateFlashCravingBottomSheet> createState() => _CreateFlashCravingBottomSheetState();
}

class _CreateFlashCravingBottomSheetState extends State<CreateFlashCravingBottomSheet> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String _selectedCategory = 'food';

  final List<Map<String, String>> _categories = [
    {'id': 'coffee', 'label': 'Coffee & Chat', 'emoji': '☕'},
    {'id': 'cocktails', 'label': 'Cocktails & Drinks', 'emoji': '🍸'},
    {'id': 'dinner', 'label': 'Dinner & Date', 'emoji': '🍣'},
    {'id': 'cinema', 'label': 'Cinema & Movies', 'emoji': '🎬'},
    {'id': 'food', 'label': 'Food & Dining', 'emoji': '🍕'},
    {'id': 'nightlife', 'label': 'Nightlife & Clubs', 'emoji': '🪩'},
    {'id': 'fitness', 'label': 'Workout / Gym', 'emoji': '💪'},
    {'id': 'events', 'label': 'Events & Shows', 'emoji': '🎟️'},
    {'id': 'spontaneous', 'label': 'Spontaneous', 'emoji': '⚡'},
    {'id': 'travel', 'label': 'Roadtrips / Travel', 'emoji': '✈️'},
  ];

  final List<String> _inspirationPrompts = [
    "Craving a cozy latte & deep conversation this afternoon ☕",
    "Rooftop cocktails & sunset vibes tonight 🍸",
    "Looking for a dinner date at that new Italian spot 🍝",
    "Spontaneous late-night cinema run for the new release 🎬",
    "Gym workout partner for evening leg day 💪",
    "Craving a late-night sushi run tonight 🍣",
    "Looking for someone to attend the Afrobeats festival with 🎟️",
    "Spontaneous beach walk and ice cream this weekend 🍦",
  ];

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<UserData>()) {
      final user = Get.find<UserData>();
      _locationController.text = user.address.isNotEmpty ? user.address : "Nearby";
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FlashCravingsController>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFF160D12),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.r),
            topRight: Radius.circular(28.r),
          ),
          border: Border.all(color: CraveColors.primaryColor.withOpacity(0.3), width: 1),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Title
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CraveColors.primaryColor.withOpacity(0.2),
                    ),
                    child: Text("🔥", style: TextStyle(fontSize: 20.sp)),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Broadcast a Flash Craving",
                          style: CraveTextStyles.title2(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 17.sp,
                          ),
                        ),
                        Text(
                          "Live for 24 hours to find spontaneous companions",
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white60,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),

              // Category Selector
              Text(
                "SELECT CATEGORY",
                style: CraveTextStyles.caption2(context).copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 10.h),
              SizedBox(
                height: 38.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => SizedBox(width: 8.w),
                  itemBuilder: (context, idx) {
                    final cat = _categories[idx];
                    final isSelected = _selectedCategory == cat['id'];

                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat['id']!),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: isSelected ? CraveColors.primaryColor : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isSelected ? CraveColors.primaryColor : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(cat['emoji']!, style: TextStyle(fontSize: 13.sp)),
                            SizedBox(width: 6.w),
                            Text(
                              cat['label']!,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 18.h),

              // Craving Text Input
              Text(
                "WHAT ARE YOU CRAVING?",
                style: CraveTextStyles.caption2(context).copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.white12),
                ),
                child: TextField(
                  controller: _textController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "e.g. Craving late-night tacos & spontaneous banter tonight in Lekki...",
                    hintStyle: TextStyle(color: Colors.white38, fontSize: 13.sp),
                    contentPadding: EdgeInsets.all(14.w),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 12.h),

              // Quick Inspiration Chips
              Text(
                "Quick ideas (tap to use):",
                style: TextStyle(color: Colors.white54, fontSize: 11.sp),
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: _inspirationPrompts.take(3).map((prompt) {
                  return GestureDetector(
                    onTap: () => setState(() => _textController.text = prompt),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        prompt,
                        style: TextStyle(color: Colors.white70, fontSize: 10.sp),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 16.h),

              // Location Input
              Text(
                "LOCATION",
                style: CraveTextStyles.caption2(context).copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: Colors.white12),
                ),
                child: TextField(
                  controller: _locationController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: Icon(PhosphorIconsFill.mapPin, color: CraveColors.primaryColor, size: 18.sp),
                    hintText: "Location (e.g. Ikeja, Lagos)",
                    hintStyle: TextStyle(color: Colors.white38, fontSize: 13.sp),
                    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 24.h),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await controller.postCraving(
                      text: _textController.text,
                      category: _selectedCategory,
                      locationName: _locationController.text,
                    );
                    if (success && mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CraveColors.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    elevation: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("🔥", style: TextStyle(fontSize: 18.sp)),
                      SizedBox(width: 8.w),
                      Text(
                        "Broadcast for 24 Hours",
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }
}
