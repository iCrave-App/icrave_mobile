import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/for_you/presentation/widget/image_carousel.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';

class ForYouProfileScreen extends StatelessWidget {
  final ForYouPotentialMatch forYouPotentialMatch;
  const ForYouProfileScreen({super.key, required this.forYouPotentialMatch});

  @override
  Widget build(BuildContext context) {
    final matchProfile = forYouPotentialMatch.profile;
    final forYouCtrl = Get.find<ForYouController>();

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 25.h,
              ),
              _forYouAppBar(context, matchProfile.firstName, matchProfile.id, forYouCtrl),
              SizedBox(
                height: 20.h,
              ),
              ImageCarousel(
                images: matchProfile.pictures.map((p) => p.url).toList(),
              ),
              SizedBox(
                height: 15.h,
              ),
              Row(
                children: [
                  Text.rich(TextSpan(
                      text: "${matchProfile.firstName}, ",
                      style:
                          TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w700),
                      children: [
                        TextSpan(
                            text: matchProfile.age.toString(),
                            style: const TextStyle(fontWeight: FontWeight.w400))
                      ])),
                  if (matchProfile.isVerified) ...[
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.verified,
                      color: Colors.blue,
                      size: 22.sp,
                    ),
                  ],
                ],
              ),
              SizedBox(
                height: 12.h,
              ),
              Text(
                matchProfile.bio ?? "",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
              ),
              SizedBox(
                height: 12.h,
              ),
              Row(
                children: [
                  BioContainer(
                    text: "${forYouPotentialMatch.distance} km away",
                    asset: "${CraveConstants.baseSvg}/map.svg",
                    color: const Color.fromRGBO(253, 244, 244, 1),
                    opacity: 1,
                    textColor: const Color.fromRGBO(211, 47, 47, 1),
                  ),
                  SizedBox(width: 16.w),
                  BioContainer(
                    text: LocationUtils.toGenericAddress(matchProfile.address).isNotEmpty
                        ? LocationUtils.toGenericAddress(matchProfile.address)
                        : 'Nearby',
                    asset: "${CraveConstants.baseSvg}/house.svg",
                    color: const Color.fromRGBO(253, 244, 244, 1),
                    opacity: 1,
                    textColor: const Color.fromRGBO(211, 47, 47, 1),
                  ),
                ],
              ),
              SizedBox(
                height: 35.h,
              ),
              _decisionButtons(context, forYouCtrl, matchProfile.id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _forYouAppBar(BuildContext context, String matchName, String targetUserId, ForYouController forYouCtrl) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Icon(
                  Icons.arrow_back_outlined,
                  size: 24.sp,
                  color: Colors.red,
                ),
              ),
            ),
            SizedBox(
              width: 12.w,
            ),
            Text(
              "Meet $matchName",
              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.black87),
          onSelected: (value) {
            if (value == 'report') {
              _showReportDialog(context, targetUserId, forYouCtrl);
            } else if (value == 'block') {
              _showBlockDialog(context, targetUserId, forYouCtrl);
            }
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text('Report Profile'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  Icon(Icons.block, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Block User'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showReportDialog(BuildContext context, String targetUserId, ForYouController forYouCtrl) {
    final reasons = ["Inappropriate Photos", "Harassment or Bullying", "Fake Profile / Spam", "Other"];
    String selectedReason = reasons.first;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Report Profile"),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: reasons.map((r) => RadioListTile<String>(
              title: Text(r, style: const TextStyle(fontSize: 14)),
              value: r,
              groupValue: selectedReason,
              onChanged: (val) {
                if (val != null) setState(() => selectedReason = val);
              },
            )).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: CraveColors.red),
            onPressed: () async {
              try {
                final api = Get.find<Api>();
                await api.dio!.post(
                  CraveEndpoints.reportUser,
                  data: {
                    "reportedUserId": targetUserId,
                    "reason": selectedReason,
                  },
                );
                await forYouCtrl.passUser(targetUserId);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) Navigator.pop(context);
                Get.snackbar(
                  "Report Submitted",
                  "Thank you. Our moderation team will review this profile.",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: CraveColors.red,
                  colorText: Colors.white,
                );
              } catch (_) {
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text("Submit Report", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showBlockDialog(BuildContext context, String targetUserId, ForYouController forYouCtrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Block User"),
        content: const Text("Are you sure you want to block this user? They will no longer appear in your feed."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: CraveColors.red),
            onPressed: () async {
              try {
                final api = Get.find<Api>();
                await api.dio!.post(
                  CraveEndpoints.blockUser,
                  data: {"blockedUserId": targetUserId},
                );
                await forYouCtrl.passUser(targetUserId);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) Navigator.pop(context);
                Get.snackbar(
                  "User Blocked",
                  "User has been blocked successfully.",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: CraveColors.red,
                  colorText: Colors.white,
                );
              } catch (_) {
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text("Block", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _decisionButtons(BuildContext context, ForYouController forYouCtrl, String targetUserId) {
    return Column(children: [
      darkRedGradientButton("Let’s see where this could go", () async {
        await forYouCtrl.likeUser(targetUserId);
        if (context.mounted) {
          Navigator.pop(context);
          Get.snackbar(
            "Match Liked!",
            "Your interest has been sent.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: CraveColors.red,
            colorText: Colors.white,
          );
        }
      }),
      SizedBox(height: 12.h),
      InkWell(
        onTap: () async {
          await forYouCtrl.passUser(targetUserId);
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
        child: SizedBox(
          height: 40.h,
          child: Center(
            child: Text(
              "No, not Interested",
              style: TextStyle(
                color: const Color.fromRGBO(211, 47, 47, 1),
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        height: 30.h,
      )
    ]);
  }

  Widget darkRedGradientButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(211, 47, 47, 1),
              Color.fromRGBO(138, 0, 0, 1)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
