import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/enhanced_blind_date_controller.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../controllers/blind_date_controller.dart';

class BlindDateMatchScreen extends StatelessWidget {
  final Map<String, dynamic> blindDateRequest;
  
  const BlindDateMatchScreen({super.key, required this.blindDateRequest});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EnhancedBlindDateController());
    final blindDateController = Get.find<BlindDateController>();
    final matches = List<Map<String, dynamic>>.from(blindDateRequest['suggestedMatches'] ?? []);
    
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Your Matches"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : matches.isEmpty
          ? _buildNoMatchesView()
          : ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];
                return _buildMatchCard(controller, match,blindDateController);
              },
            )
      ),
    );
  }

  Widget _buildNoMatchesView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            PhosphorIcons.heart(),
            size: 64.sp,
            color: Colors.grey,
          ),
          SizedBox(height: 16.h),
          Text(
            'No matches found yet',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Our team is working on finding your perfect match!',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(EnhancedBlindDateController controller, Map<String, dynamic> match, BlindDateController blindDateController) {
    final user = match['user'] ?? {};
    final score = match['score'] ?? 0;
    final userId = user['_id'] ?? '';
    final userName = '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}';
    final age = _calculateAge(user['dob']);
    final pictures = List<Map<String, dynamic>>.from(user['pictures'] ?? []);
    final profileImage = pictures.isNotEmpty ? pictures.first['url'] : null;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Image and Basic Info
          Container(
            height: 200.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              image: profileImage != null
                ? DecorationImage(
                    image: NetworkImage(profileImage),
                    fit: BoxFit.cover,
                  )
                : null,
              color: profileImage == null ? Colors.grey.shade300 : null,
            ),
            child: Stack(
              children: [
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
                // Match score badge
                Positioned(
                  top: 12.h,
                  right: 12.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${score.round()}% Match',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // User info at bottom
                Positioned(
                  bottom: 12.h,
                  left: 12.w,
                  right: 12.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (age != null)
                        Text(
                          'Age $age',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14.sp,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Action buttons
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Bio preview
                if (user['bio'] != null && user['bio'].isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      user['bio'],
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.black87,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                // Action buttons row
                Row(
                  children: [
                    // Select button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () => blindDateController.selectDateMatch(
                          blindDateRequest['_id'],
                          userId,
                        // controller.selectBlindDateMatch(
                        //   blindDateRequest['_id'],
                        //   userId,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          'Select Match',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Share button
                    _buildActionButton(
                      icon: PhosphorIcons.shareNetwork(),
                      onTap: () => controller.shareProfile(userId, userName),
                      color: Colors.blue,
                    ),
                    SizedBox(width: 8.w),
                    // More options button
                    _buildActionButton(
                      icon: PhosphorIcons.dotsThreeVertical(),
                      onTap: () => _showMoreOptions(controller, userId, userName),
                      color: Colors.grey,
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

  Widget _buildActionButton({
    required PhosphorIconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(
          icon,
          color: color,
          size: 20.sp,
        ),
      ),
    );
  }

  void _showMoreOptions(EnhancedBlindDateController controller, String userId, String userName) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'More Options',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 20.h),
            _buildBottomSheetOption(
              icon: PhosphorIcons.flag(),
              title: 'Report User',
              subtitle: 'Report inappropriate behavior',
              onTap: () {
                Get.back();
                controller.showReportDialog(userId, userName);
              },
              color: Colors.orange,
            ),
            SizedBox(height: 12.h),
            _buildBottomSheetOption(
              icon: PhosphorIcons.prohibit(),
              title: 'Block User',
              subtitle: 'Block this user permanently',
              onTap: () {
                Get.back();
                controller.showBlockDialog(userId, userName);
              },
              color: Colors.red,
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required PhosphorIconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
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
            Icon(
              PhosphorIcons.caretRight(),
              color: Colors.grey,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }

  int? _calculateAge(String? dob) {
    if (dob == null) return null;
    try {
      final birthDate = DateTime.parse(dob);
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month || 
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return null;
    }
  }
}