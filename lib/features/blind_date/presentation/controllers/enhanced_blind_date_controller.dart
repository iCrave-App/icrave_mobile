import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class EnhancedBlindDateController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  var isLoading = false.obs;
  var blindDateRequests = <Map<String, dynamic>>[].obs;
  var selectedMatch = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadBlindDateRequests();
  }

  Future<void> loadBlindDateRequests() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get('/blind-date');
      
      if (response.isSuccess && response.data != null) {
        blindDateRequests.assignAll(List<Map<String, dynamic>>.from(response.data));
      }
    } catch (e) {
      showError('Failed to load blind date requests: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectBlindDateMatch(String blindDateId, String matchUserId) async {
    try {
      isLoading.value = true;
      
      final response = await _apiService.post('/blind-date/$blindDateId/select-match', {
        'matchUserId': matchUserId,
      });
      
      if (response.isSuccess) {
        showSuccess('Match selected! They will be notified about your request.');
        await loadBlindDateRequests();
      } else {
        showError(response.message ?? 'Failed to select match');
      }
    } catch (e) {
      showError('Failed to select match: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> respondToBlindDateRequest(String blindDateId, bool accept) async {
    try {
      isLoading.value = true;
      
      final endpoint = accept ? 'accept' : 'decline';
      final response = await _apiService.patch('/blind-date/$blindDateId/$endpoint', {});
      
      if (response.isSuccess) {
        final message = accept 
          ? 'Blind date request accepted! You can now chat and plan your date.'
          : 'Blind date request declined.';
        showSuccess(message);
        await loadBlindDateRequests();
      } else {
        showError(response.message ?? 'Failed to respond to request');
      }
    } catch (e) {
      showError('Failed to respond to request: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> blockUser(String userId, String reason) async {
    try {
      isLoading.value = true;
      
      final response = await _apiService.post('/match/block', {
        'targetUserId': userId,
        'reason': reason,
      });
      
      if (response.isSuccess) {
        showSuccess('User blocked successfully');
        await loadBlindDateRequests();
      } else {
        showError(response.message ?? 'Failed to block user');
      }
    } catch (e) {
      showError('Failed to block user: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> shareProfile(String userId, String userName) async {
    try {
      final shareText = 'Check out $userName on iCrave! Download the app to connect: https://icrave.app/profile/$userId';
      await Share.share(shareText, subject: 'Check out this profile on iCrave');
    } catch (e) {
      showError('Failed to share profile: $e');
    }
  }

  Future<void> reportUser(String userId, String reason) async {
    try {
      isLoading.value = true;
      
      final response = await _apiService.post('/match/report', {
        'targetUserId': userId,
        'reason': reason,
      });
      
      if (response.isSuccess) {
        showSuccess('User reported successfully. Our team will review this report.');
      } else {
        showError(response.message ?? 'Failed to report user');
      }
    } catch (e) {
      showError('Failed to report user: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void showBlockDialog(String userId, String userName) {
    Get.dialog(
      AlertDialog(
        title: Text('Block $userName?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to block this user? This action cannot be undone.'),
            SizedBox(height: 16),
            Text('Reason (optional):'),
            SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                hintText: 'Enter reason...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Store reason
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              blockUser(userId, 'User blocked from blind date');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Block', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void showReportDialog(String userId, String userName) {
    final reasons = [
      'Inappropriate behavior',
      'Fake profile',
      'Harassment',
      'Spam',
      'Other'
    ];
    
    String selectedReason = reasons.first;
    
    Get.dialog(
      AlertDialog(
        title: Text('Report $userName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Why are you reporting this user?'),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedReason,
              items: reasons.map((reason) => DropdownMenuItem(
                value: reason,
                child: Text(reason),
              )).toList(),
              onChanged: (value) => selectedReason = value!,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              reportUser(userId, selectedReason);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Report', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}