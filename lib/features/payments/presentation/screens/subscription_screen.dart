import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/payments/presentation/controllers/payments_controller.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PaymentsController());
    
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Premium Plans"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              children: [
                _buildActiveSubscription(controller),
                SizedBox(height: 24.h),
                _buildAvailablePlans(controller),
                SizedBox(height: 24.h),
                _buildRestoreButton(controller),
              ],
            ),
          )
      ),
    );
  }

  Widget _buildActiveSubscription(PaymentsController controller) {
    return Obx(() {
      final active = controller.activeSubscription.value;
      if (active == null) return SizedBox.shrink();
      
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red, Colors.red.shade700],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.star, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  'Active Subscription',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              active.planDisplayName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Expires: ${_formatDate(active.endDate)}',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 12.h),
            if (active.autoRenew)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'Auto-renewing',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAvailablePlans(PaymentsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Plan',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16.h),
        Obx(() => Column(
          children: controller.availableProducts.map((product) {
            return _buildPlanCard(controller, product);
          }).toList(),
        )),
      ],
    );
  }

  Widget _buildPlanCard(PaymentsController controller, ProductDetails product) {
    final isPopular = product.id.contains('premium');
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: isPopular ? Colors.red : Colors.grey.shade300,
          width: isPopular ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Stack(
        children: [
          if (isPopular)
            Positioned(
              top: 0,
              right: 20.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8.r),
                    bottomRight: Radius.circular(8.r),
                  ),
                ),
                child: Text(
                  'POPULAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getPlanName(product.id),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          product.price,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => controller.purchaseSubscription(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Subscribe',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ..._getPlanFeatures(product.id).map((feature) => 
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          feature,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestoreButton(PaymentsController controller) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => controller.restorePurchases(),
        child: Text(
          'Restore Purchases',
          style: TextStyle(
            color: Colors.red,
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  String _getPlanName(String productId) {
    if (productId.contains('basic')) return 'Basic Plan';
    if (productId.contains('premium')) return 'Premium Plan';
    if (productId.contains('gold')) return 'Gold Plan';
    return 'Plan';
  }

  List<String> _getPlanFeatures(String productId) {
    if (productId.contains('basic')) {
      return [
        'Unlimited likes',
        'See who liked you',
        'Ad-free experience',
      ];
    } else if (productId.contains('premium')) {
      return [
        'Everything in Basic',
        'Super likes',
        'Boost your profile',
        'Advanced filters',
      ];
    } else if (productId.contains('gold')) {
      return [
        'Everything in Premium',
        'Priority support',
        'Exclusive features',
        'Monthly profile boost',
      ];
    }
    return [];
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}