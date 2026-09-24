import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/gift/data/virtual_gift_model.dart';
import 'package:icrave_mobile/features/gift/presentation/controllers/gift_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class CoinTopUpSheet extends StatelessWidget {
  const CoinTopUpSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CoinTopUpSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final giftCtrl = Get.find<GiftController>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF140D11),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(
          color: CraveColors.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: SafeArea(
        top: false,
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

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.amber.withOpacity(0.2),
                      ),
                      child: const Text("🪙", style: TextStyle(fontSize: 22)),
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Coin Wallet",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Obx(() => Text(
                              "Current balance: ${giftCtrl.userCoins.value} Coins",
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            )),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white60),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              "Coins are used to shower room hosts, live speakers, and matches with virtual gifts! ✨",
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
            ),
            SizedBox(height: 18.h),

            // Packages List
            Obx(() {
              final packages = giftCtrl.coinPackages;
              return Column(
                children: packages.map((pkg) => _buildPackageCard(context, pkg, giftCtrl)).toList(),
              );
            }),
            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(BuildContext context, CoinPackage pkg, GiftController giftCtrl) {
    final bool hasBadge = pkg.badge != null && pkg.badge!.isNotEmpty;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1418),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: hasBadge ? Colors.amber.withOpacity(0.8) : Colors.white12,
          width: hasBadge ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withOpacity(0.15),
            ),
            child: const Text("🪙", style: TextStyle(fontSize: 20)),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "${pkg.coins} Coins",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (hasBadge) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          pkg.badge!,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (pkg.bonusPercentage != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    "+${pkg.bonusPercentage}% Extra Bonus Coins",
                    style: TextStyle(color: Colors.greenAccent, fontSize: 11.sp),
                  ),
                ],
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              giftCtrl.topUpCoins(pkg);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CraveColors.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
            child: Text(
              "\$${pkg.priceUsd.toStringAsFixed(2)}",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
