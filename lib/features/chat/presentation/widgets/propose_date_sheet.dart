import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ProposeDateSheet extends StatefulWidget {
  final String recipientName;
  final ConversationController? controller;
  final PotentialMatch? recipientUserData;
  final String? channelId;
  final String? recipientUserId;

  const ProposeDateSheet({
    super.key,
    required this.recipientName,
    this.controller,
    this.recipientUserData,
    this.channelId,
    this.recipientUserId,
  });

  static void show(
    BuildContext context, {
    required String recipientName,
    ConversationController? controller,
    PotentialMatch? recipientUserData,
    String? channelId,
    String? recipientUserId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProposeDateSheet(
        recipientName: recipientName,
        controller: controller,
        recipientUserData: recipientUserData,
        channelId: channelId,
        recipientUserId: recipientUserId,
      ),
    );
  }

  @override
  State<ProposeDateSheet> createState() => _ProposeDateSheetState();
}

class _ProposeDateSheetState extends State<ProposeDateSheet> {
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, String>> _activities = [
    {'label': 'Coffee & Chat', 'emoji': '☕'},
    {'label': 'Cocktails & Drinks', 'emoji': '🍸'},
    {'label': 'Dinner & Date', 'emoji': '🍣'},
    {'label': 'Cinema & Movie', 'emoji': '🎬'},
    {'label': 'Sunset Walk', 'emoji': '🚶'},
    {'label': 'Dessert & Gelato', 'emoji': '🍦'},
    {'label': 'Art Gallery', 'emoji': '🎨'},
    {'label': 'Spontaneous Outing', 'emoji': '⚡'},
  ];

  late String _selectedActivity;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _selectedActivity = _activities[0]['label']!;
    _selectedDate = DateTime.now().add(const Duration(days: 1));
    _selectedTime = const TimeOfDay(hour: 19, minute: 30);
  }

  @override
  void dispose() {
    _venueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: CraveColors.primaryColor,
              onPrimary: Colors.white,
              surface: const Color(0xFF1F1219),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: CraveColors.primaryColor,
              onPrimary: Colors.white,
              surface: const Color(0xFF1F1219),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _sendProposal() async {
    String venue = _venueController.text.trim();
    if (venue.isEmpty) {
      venue = "A cozy spot nearby (TBD)";
    }

    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    setState(() {
      _isSending = true;
    });

    ConversationController? ctrl = widget.controller;
    if (ctrl == null && Get.isRegistered<ConversationController>()) {
      ctrl = Get.find<ConversationController>();
    }

    if (ctrl == null) {
      String chId = widget.channelId ?? '';
      String recId = widget.recipientUserId ?? '';
      final user = widget.recipientUserData;
      if (user != null) {
        if (chId.isEmpty) chId = user.profile.agoraUsername;
        if (recId.isEmpty) {
          recId = user.profile.id.isNotEmpty
              ? user.profile.id
              : (user.id.isNotEmpty ? user.id : user.matchUserId);
        }
      }

      if (chId.trim().isEmpty && recId.isNotEmpty && Get.isRegistered<MatchesService>()) {
        try {
          final res = await Get.find<MatchesService>().getUserProfile(recId);
          if (res.isSuccess && res.data != null) {
            final data = res.data;
            chId = data['agoraUsername']?.toString() ??
                data['profile']?['agoraUsername']?.toString() ??
                '';
          }
        } catch (_) {}
      }

      if (chId.trim().isEmpty) {
        chId = recId;
      }

      if (chId.isNotEmpty) {
        ctrl = Get.put(ConversationController(
          channelId: chId,
          recipientUserId: recId,
        ));
      }
    }

    if (ctrl == null) {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
        if (Navigator.canPop(context)) Navigator.of(context).pop();
      }
      showError('Chat session not found. Please re-open the conversation.');
      return;
    }

    try {
      await ctrl.sendDateProposal(
        activity: _selectedActivity,
        venue: venue,
        dateTime: combinedDateTime,
        note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
      );
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.of(context).pop();
        showSuccess('Date proposal sent to ${widget.recipientName}! 🤞');
      }
    } catch (e) {
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.of(context).pop();
        showError('Failed to send date proposal: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFF180E14),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.r),
            topRight: Radius.circular(28.r),
          ),
          border: Border.all(
            color: CraveColors.primaryColor.withOpacity(0.35),
            width: 1.2,
          ),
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
                  Text("📅", style: TextStyle(fontSize: 22.sp)),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Propose a Real-Life Date",
                          style: CraveTextStyles.title2(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          "Invite ${widget.recipientName} out on a spontaneous rendezvous",
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white60,
                            fontSize: 11.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              // Activity Picker
              Text(
                "Choose Date Activity",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: _activities.map((act) {
                  final isSelected = _selectedActivity == act['label'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedActivity = act['label']!;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? CraveColors.primaryColor
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isSelected ? CraveColors.primaryColor : Colors.white12,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(act['emoji']!, style: TextStyle(fontSize: 12.sp)),
                          SizedBox(width: 6.w),
                          Text(
                            act['label']!,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 11.5.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 18.h),

              // Venue
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Venue or Spot",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
                  ),
                  Text(
                    "Optional (Defaults to nearby)",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              TextField(
                controller: _venueController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "e.g., The Met Lounge, or leave empty for nearby",
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 13.sp),
                  prefixIcon: Icon(
                    PhosphorIconsFill.mapPin,
                    color: CraveColors.pinkColor,
                    size: 18.sp,
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: const BorderSide(color: CraveColors.primaryColor),
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
                ),
              ),

              SizedBox(height: 14.h),

              // Date & Time Selectors Row
              Row(
                children: [
                  // Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Date",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        GestureDetector(
                          onTap: _pickDate,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: Row(
                              children: [
                                Icon(PhosphorIconsBold.calendarBlank, color: CraveColors.primaryColor, size: 16.sp),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    DateFormat('EEE, MMM d').format(_selectedDate),
                                    style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Time
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Time",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        GestureDetector(
                          onTap: _pickTime,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: Row(
                              children: [
                                Icon(PhosphorIconsBold.clock, color: CraveColors.primaryColor, size: 16.sp),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    _selectedTime.format(context),
                                    style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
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

              SizedBox(height: 14.h),

              // Note
              Text(
                "Personal Note (Optional)",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(height: 6.h),
              TextField(
                controller: _noteController,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "Add a warm note, e.g. Drinks on me! ✨",
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 12.sp),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: const BorderSide(color: CraveColors.primaryColor),
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
                ),
              ),

              SizedBox(height: 22.h),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _sendProposal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CraveColors.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    elevation: 4,
                  ),
                  child: _isSending
                      ? SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("💌", style: TextStyle(fontSize: 16.sp)),
                            SizedBox(width: 8.w),
                            Text(
                              "Send Date Invitation",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}
