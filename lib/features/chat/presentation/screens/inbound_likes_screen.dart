import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:icrave_mobile/features/chat/data/inbound_like_model.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/subscription_page.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class InboundLikesScreen extends StatefulWidget {
  static const String path = "/inboundLikesScreen";

  const InboundLikesScreen({super.key});

  @override
  State<InboundLikesScreen> createState() => _InboundLikesScreenState();
}

class _InboundLikesScreenState extends State<InboundLikesScreen> {
  final DashboardController dashboardCtrl = Get.find<DashboardController>();

  @override
  void initState() {
    super.initState();
    dashboardCtrl.fetchInboundLikes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            PhosphorIcons.caretLeft(PhosphorIconsStyle.bold),
            color: const Color(0xFF1E1E2D),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(
              "Craved You",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E1E2D),
                fontSize: 18.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Obx(() {
              final count = dashboardCtrl.totalInboundLikes.value;
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: CraveColors.primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  "$count",
                  style: TextStyle(
                    color: CraveColors.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
              );
            }),
          ],
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        if (dashboardCtrl.isLoadingInboundLikes.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: CraveColors.primaryColor,
            ),
          );
        }

        final likes = dashboardCtrl.inboundLikes;
        final isVip = dashboardCtrl.isVipUser.value;

        return RefreshIndicator(
          color: CraveColors.primaryColor,
          onRefresh: () => dashboardCtrl.fetchInboundLikes(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // VIP Promo Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
                  child: _buildVipPromoBanner(isVip),
                ),
              ),

              // Empty State
              if (likes.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                )
              else
                // Grid of Likers
                SliverPadding(
                  padding: EdgeInsets.all(16.w),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 14.h,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final like = likes[index];
                        return _buildLikeCard(like, isVip);
                      },
                      childCount: likes.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildVipPromoBanner(bool isVip) {
    if (isVip) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF232526), Color(0xFF414345)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                PhosphorIcons.crown(PhosphorIconsStyle.fill),
                color: const Color(0xFFFFD700),
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "VIP Unlocked 👑",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                  Text(
                    "You can see everyone who craves you and match instantly.",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Free User Banner
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CraveColors.dark_red,
            CraveColors.primaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: CraveColors.primaryColor.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
              color: const Color(0xFFFFE082),
              size: 22.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "See Who Craves You",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Unlock VIP to unblur profiles and match immediately!",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ElevatedButton(
            onPressed: () => Get.to(() => const SubscriptionPage()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              elevation: 0,
            ),
            child: Text(
              "Get VIP",
              style: TextStyle(
                color: CraveColors.dark_red,
                fontWeight: FontWeight.bold,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikeCard(InboundLike like, bool isVip) {
    if (!isVip || like.isBlurred) {
      return GestureDetector(
        onTap: () => Get.to(() => const SubscriptionPage()),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            color: const Color(0xFF1E1E2D),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Blurred Background Image
              if (like.photo != null && like.photo!.isNotEmpty)
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: CachedNetworkImage(
                    imageUrl: like.photo!,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2B1055), Color(0xFF7597DE)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

              // Dark Overlay
              Container(
                color: Colors.black.withOpacity(0.35),
              ),

              // Lock & VIP Teaser Overlay
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFD700),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        PhosphorIcons.lockSimple(PhosphorIconsStyle.fill),
                        color: const Color(0xFFFFD700),
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      like.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Unlock with VIP",
                      style: TextStyle(
                        color: const Color(0xFFFFD700),
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Note Attached Badge
              if (like.hasNote)
                Positioned(
                  top: 10.h,
                  left: 10.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: CraveColors.primaryColor.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIcons.chatTeardropText(PhosphorIconsStyle.fill),
                          color: Colors.white,
                          size: 11.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "Note",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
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
      );
    }

    // VIP Card (Unblurred with full actions)
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // User Photo
          if (like.photo != null && like.photo!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: like.photo!,
              fit: BoxFit.cover,
            )
          else
            Container(
              color: Colors.grey.shade200,
              child: Icon(
                PhosphorIcons.user(PhosphorIconsStyle.regular),
                color: Colors.grey.shade400,
                size: 48.sp,
              ),
            ),

          // Gradient for readability
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.85),
                  ],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Crave Note snippet if present
          if (like.comment != null && like.comment!.isNotEmpty)
            Positioned(
              top: 10.h,
              left: 10.w,
              right: 10.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: CraveColors.primaryColor.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIcons.chatTeardropText(PhosphorIconsStyle.fill),
                      color: CraveColors.primaryColor,
                      size: 13.sp,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        like.comment!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom details & actions
          Positioned(
            bottom: 10.h,
            left: 10.w,
            right: 10.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        like.age != null
                            ? "${like.name}, ${like.age}"
                            : like.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (like.isVerified)
                      Padding(
                        padding: EdgeInsets.only(left: 4.w),
                        child: Icon(
                          PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                          color: const Color(0xFF00C48C),
                          size: 14.sp,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8.h),
                // Action Buttons: Pass & Crave Back
                Row(
                  children: [
                    // Pass
                    GestureDetector(
                      onTap: () {
                        dashboardCtrl.inboundLikes.remove(like);
                        dashboardCtrl.totalInboundLikes.value =
                            (dashboardCtrl.totalInboundLikes.value - 1)
                                .clamp(0, 999999);
                      },
                      child: Container(
                        padding: EdgeInsets.all(7.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIcons.x(PhosphorIconsStyle.bold),
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Crave Back
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final res = await dashboardCtrl.interactMatch(
                            like.userId,
                            'like',
                          );
                          dashboardCtrl.inboundLikes.remove(like);
                          dashboardCtrl.totalInboundLikes.value =
                              (dashboardCtrl.totalInboundLikes.value - 1)
                                  .clamp(0, 999999);
                          if (res != null && res.isMatch) {
                            Get.snackbar(
                              "It's a Match! ❤️",
                              "You and ${like.name} craved each other! Go say hello.",
                              backgroundColor: CraveColors.primaryColor,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.TOP,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CraveColors.primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              PhosphorIcons.heart(PhosphorIconsStyle.fill),
                              color: Colors.white,
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              "Crave Back",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: CraveColors.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                PhosphorIcons.heartBreak(PhosphorIconsStyle.regular),
                color: CraveColors.primaryColor,
                size: 48.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "No new Craves yet",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E1E2D),
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              "Keep your profile active, add a Voice Bio, or join a Room to get noticed!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
