import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class BlockedUsersScreen extends StatefulWidget {
  static const String path = "/blockedUsersScreen";

  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  final Api _api = Get.find<Api>();
  List<dynamic> _blockedUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBlockedUsers();
  }

  Future<void> _fetchBlockedUsers() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await _api.dio!.get("${CraveEndpoints.baseUrl}/match/blocked");
      if (response.statusCode == 200 && response.data['data'] != null) {
        setState(() {
          _blockedUsers = response.data['data'] as List<dynamic>;
        });
      }
    } catch (e) {
      // Gracefully handle empty or error state
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _unblockUser(String blockedUserId) async {
    try {
      await _api.dio!.post(
        CraveEndpoints.blockUser,
        data: {"blockedUserId": blockedUserId},
      );
      setState(() {
        _blockedUsers.removeWhere((item) =>
            (item['blockedUserId']?['_id'] ?? item['blockedUserId'] ?? item['_id']) == blockedUserId);
      });
      Get.snackbar(
        "User Unblocked",
        "The user has been unblocked.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: CraveColors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to unblock user.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(
        hasBackButton: true,
        title: "Blocked Users",
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: CraveColors.red),
            )
          : _blockedUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shield_outlined, size: 64, color: Colors.grey[400]),
                      SizedBox(height: 16.h),
                      Text(
                        "No Blocked Users",
                        style: CraveTextStyles.body2(context).copyWith(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "Users you block will appear here.",
                        style: CraveTextStyles.caption1(context).copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: _blockedUsers.length,
                  itemBuilder: (context, index) {
                    final item = _blockedUsers[index];
                    final user = item['blockedUserId'] is Map ? item['blockedUserId'] : {};
                    final name = user['firstName'] != null
                        ? "${user['firstName']} ${user['lastName'] ?? ''}"
                        : "Blocked User";
                    final avatar = user['pictures'] != null && (user['pictures'] as List).isNotEmpty
                        ? user['pictures'][0]['url']
                        : '';
                    final userId = user['_id'] ?? item['_id'] ?? '';

                    return Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24.r,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                            child: avatar.isEmpty
                                ? const Icon(Icons.person, color: Colors.grey)
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              name,
                              style: CraveTextStyles.body2(context).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _unblockUser(userId),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: CraveColors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: const Text(
                              "Unblock",
                              style: TextStyle(color: CraveColors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
