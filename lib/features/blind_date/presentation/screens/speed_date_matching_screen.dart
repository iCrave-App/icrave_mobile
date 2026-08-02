import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/speed_date_ongoing_screen.dart';

class SpeedDateMatchingScreen extends StatefulWidget {
  static const String path = "/speeddatematchingscreen";
  const SpeedDateMatchingScreen({super.key});

  @override
  State<SpeedDateMatchingScreen> createState() => _SpeedDateMatchingScreenState();
}

class _SpeedDateMatchingScreenState extends State<SpeedDateMatchingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _matchingTimer;
  final Api _api = Get.find<Api>();
  bool _isCancelled = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _startQueuePolling();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _matchingTimer?.cancel();
    super.dispose();
  }

  void _startQueuePolling() {
    // Poll the backend queue immediately, then every 3 seconds
    _pollQueue();
    _matchingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isCancelled) {
        _pollQueue();
      }
    });
  }

  Future<void> _pollQueue() async {
    try {
      final response = await _api.dio.post(CraveEndpoints.generateIcebreakers.replaceAll('chat/icebreakers', 'blind-date/speed/queue'));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'];
        if (data != null && data['status'] == 'matched') {
          _matchingTimer?.cancel();
          if (mounted) {
            // Navigate to Speed Date Ongoing Video Call
            Get.off(() => SpeedDateOngoingScreen(
              channelId: data['channelId'],
              partner: data['partner'],
            ));
          }
        }
      }
    } catch (e) {
      print("Error polling speed queue: $e");
    }
  }

  void _cancelQueue() async {
    _isCancelled = true;
    _matchingTimer?.cancel();
    try {
      await _api.dio.post(CraveEndpoints.generateIcebreakers.replaceAll('chat/icebreakers', 'blind-date/speed/leave'));
    } catch (_) {}
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161616),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _cancelQueue,
                ),
              ),
              Column(
                children: [
                  Text(
                    "Speed Dating Lobby",
                    style: CraveTextStyles.title2(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Matching you with online cravers. Ready for sparks?",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[400],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              // Radar Pulse Animation
              Expanded(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          ...List.generate(3, (index) {
                            final delay = index * 0.33;
                            double pulse = _pulseController.value - delay;
                            if (pulse < 0) pulse += 1.0;
                            return Container(
                              width: (150 + 150 * pulse).w,
                              height: (150 + 150 * pulse).h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.red.withOpacity(1.0 - pulse),
                                  width: 2.w,
                                ),
                              ),
                            );
                          }),
                          Container(
                            width: 120.w,
                            height: 120.h,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.bolt,
                              color: Colors.white,
                              size: 54.sp,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    "Finding compatible matches...",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: _cancelQueue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      "Cancel",
                      style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
