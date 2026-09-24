import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class DateInvitationCard extends StatelessWidget {
  final Message message;
  final bool isSent;

  const DateInvitationCard({
    super.key,
    required this.message,
    required this.isSent,
  });

  @override
  Widget build(BuildContext context) {
    final body = message.body;
    final activity = (body['activity'] as String?)?.isNotEmpty == true
        ? body['activity'] as String
        : 'Date';
    final venue = (body['venue'] as String?)?.isNotEmpty == true
        ? body['venue'] as String
        : 'Location TBD';
    final rawDateTime = body['dateTime'] as String?;
    final note = (body['note'] as String?)?.trim();
    final status = (body['dateStatus'] as String?) ?? 'pending';

    DateTime? parsedDate;
    if (rawDateTime != null && rawDateTime.isNotEmpty) {
      parsedDate = DateTime.tryParse(rawDateTime);
    }

    final formattedDate = parsedDate != null
        ? DateFormat('EEEE, MMM d • h:mm a').format(parsedDate)
        : 'Time TBD';

    final isAccepted = status == 'accepted';
    final isDeclined = status == 'declined';
    final isPending = status == 'pending';

    return Container(
      width: 270.w,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: isSent
            ? const Color(0xFF6B0E23)
            : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isAccepted
              ? Colors.green.shade400
              : isDeclined
                  ? Colors.grey.shade400
                  : CraveColors.primaryColor.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Badge
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isSent
                      ? Colors.white.withOpacity(0.18)
                      : CraveColors.primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("📅", style: TextStyle(fontSize: 13.sp)),
                    SizedBox(width: 5.w),
                    Text(
                      "DATE PROPOSAL",
                      style: TextStyle(
                        color: isSent ? Colors.white : CraveColors.primaryColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (isAccepted)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    "CONFIRMED",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else if (isDeclined)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    "DECLINED",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 10.h),

          // Activity Title
          Text(
            activity,
            style: TextStyle(
              color: isSent ? Colors.white : Colors.black87,
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8.h),

          // Venue Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhosphorIcon(
                PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                color: isSent ? Colors.white70 : CraveColors.primaryColor,
                size: 14.sp,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  venue,
                  style: TextStyle(
                    color: isSent ? Colors.white.withOpacity(0.9) : Colors.black87,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          SizedBox(height: 6.h),

          // Date & Time Row
          Row(
            children: [
              PhosphorIcon(
                PhosphorIcons.clock(PhosphorIconsStyle.bold),
                color: isSent ? Colors.white70 : CraveColors.primaryColor,
                size: 14.sp,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  formattedDate,
                  style: TextStyle(
                    color: isSent ? Colors.white.withOpacity(0.9) : Colors.black87,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          // Note if present
          if (note != null && note.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: isSent
                    ? Colors.black.withOpacity(0.2)
                    : const Color(0xFFF7F7F8),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: isSent ? Colors.white12 : Colors.grey.shade300,
                ),
              ),
              child: Text(
                "\"$note\"",
                style: TextStyle(
                  color: isSent ? Colors.white70 : Colors.black54,
                  fontSize: 11.5.sp,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],

          SizedBox(height: 12.h),

          // Interactive Status / Action Buttons
          if (isPending) ...[
            if (!isSent) ...[
              // Recipient interactive buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (Get.isRegistered<ConversationController>()) {
                          Get.find<ConversationController>().respondToDateInvite(
                            inviteMessage: message,
                            accepted: true,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CraveColors.primaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        elevation: 1,
                      ),
                      child: Text(
                        "Accept ❤️",
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (Get.isRegistered<ConversationController>()) {
                          Get.find<ConversationController>().respondToDateInvite(
                            inviteMessage: message,
                            accepted: false,
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        side: BorderSide(color: Colors.grey.shade400),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        "Decline",
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Sender waiting badge
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Center(
                  child: Text(
                    "⏳ Waiting for response...",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ] else if (isAccepted) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("🎉", style: TextStyle(fontSize: 12.sp)),
                    SizedBox(width: 5.w),
                    Text(
                      "It's a Date! Looking forward to it ❤️",
                      style: TextStyle(
                        color: isSent ? Colors.white : Colors.green.shade700,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (isDeclined) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  "Date proposal was declined",
                  style: TextStyle(
                    color: isSent ? Colors.white60 : Colors.black45,
                    fontSize: 11.sp,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
