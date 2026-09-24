import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/explore/presentation/controllers/flash_cravings_controller.dart';
import 'package:icrave_mobile/features/explore/presentation/widgets/create_flash_craving_sheet.dart';
import 'package:icrave_mobile/features/explore/presentation/widgets/flash_craving_card.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FlashCravingsFeedScreen extends StatelessWidget {
  static const String path = "/flashCravingsFeedScreen";

  const FlashCravingsFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FlashCravingsController());

    return Scaffold(
      backgroundColor: const Color(0xFF0F090D),
      appBar: CraveRoundedAppBar(
        headerText: "🔥 Flash Cravings",
        subText: "24-Hour Spontaneous Real-World Hangouts",
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CreateFlashCravingBottomSheet.show(context),
        backgroundColor: CraveColors.primaryColor,
        icon: const Text("🔥", style: TextStyle(fontSize: 18)),
        label: Text(
          "Post Craving",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.sp),
        ),
      ),
      body: Column(
        children: [
          // Category Selector Filter Bar
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            color: const Color(0xFF140B10),
            child: SizedBox(
              height: 38.h,
              child: Obx(() {
                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => SizedBox(width: 8.w),
                  itemBuilder: (context, idx) {
                    final cat = controller.categories[idx];
                    final isSelected = controller.selectedCategory.value == cat['id'];

                    return GestureDetector(
                      onTap: () => controller.filterByCategory(cat['id']!),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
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
                );
              }),
            ),
          ),

          // Cravings Feed
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: CraveColors.primaryColor),
                );
              }

              if (controller.cravings.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.loadFeed(refresh: true),
                  color: CraveColors.primaryColor,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 120.h),
                      Center(
                        child: Column(
                          children: [
                            Text("🔥", style: TextStyle(fontSize: 48.sp)),
                            SizedBox(height: 16.h),
                            Text(
                              "No Active Cravings Yet",
                              style: CraveTextStyles.title2(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40.w),
                              child: Text(
                                "Be the first to tell the world what you crave right now! It will be live for 24 hours.",
                                style: CraveTextStyles.caption2(context).copyWith(
                                  color: Colors.white60,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            ElevatedButton(
                              onPressed: () => CreateFlashCravingBottomSheet.show(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CraveColors.primaryColor,
                                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                              ),
                              child: const Text("Post a Flash Craving", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.loadFeed(refresh: true),
                color: CraveColors.primaryColor,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  itemCount: controller.cravings.length,
                  itemBuilder: (context, index) {
                    final craving = controller.cravings[index];
                    return FlashCravingCard(craving: craving);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
