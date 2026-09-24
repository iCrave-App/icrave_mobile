import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../utils/constants/crave_colors.dart';

class SendCraveNoteDialog extends StatefulWidget {
  final String userName;
  final String? userPhoto;
  final Function(String note) onSendWithNote;
  final VoidCallback onJustLike;

  const SendCraveNoteDialog({
    super.key,
    required this.userName,
    this.userPhoto,
    required this.onSendWithNote,
    required this.onJustLike,
  });

  static Future<void> show({
    required BuildContext context,
    required String userName,
    String? userPhoto,
    required Function(String note) onSendWithNote,
    required VoidCallback onJustLike,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SendCraveNoteDialog(
        userName: userName,
        userPhoto: userPhoto,
        onSendWithNote: onSendWithNote,
        onJustLike: onJustLike,
      ),
    );
  }

  @override
  State<SendCraveNoteDialog> createState() => _SendCraveNoteDialogState();
}

class _SendCraveNoteDialogState extends State<SendCraveNoteDialog> {
  final TextEditingController _textController = TextEditingController();
  final List<String> _quickIcebreakers = [
    "Love your vibe ✨",
    "Great smile! 😊",
    "Tell me your secret spot 📍",
    "Coffee or cocktails? ☕🍸",
    "What's your playlist on repeat? 🎶",
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Header with User Avatar
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24.r),
                  child: widget.userPhoto != null && widget.userPhoto!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: widget.userPhoto!,
                          width: 48.w,
                          height: 48.h,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _buildAvatarPlaceholder(),
                        )
                      : _buildAvatarPlaceholder(),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Send a Crave Note to ${widget.userName}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E1E2D),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        "Attaching a note gives 3x higher match rate!",
                        style: TextStyle(
                          color: CraveColors.primaryColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Quick suggestion chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _quickIcebreakers.map((suggestion) {
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: ActionChip(
                      label: Text(
                        suggestion,
                        style: TextStyle(
                          color: const Color(0xFF4A4A68),
                          fontSize: 12.sp,
                        ),
                      ),
                      backgroundColor: const Color(0xFFF7F7FA),
                      side: BorderSide(color: Colors.grey.shade200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      onPressed: () {
                        setState(() {
                          _textController.text = suggestion;
                          _textController.selection = TextSelection.fromPosition(
                            TextPosition(offset: suggestion.length),
                          );
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 12.h),

            // Note Text Field
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F9),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.grey.shade200),
              ),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: TextField(
                controller: _textController,
                maxLength: 280,
                maxLines: 3,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF1E1E2D),
                ),
                decoration: InputDecoration(
                  hintText: "Say something sweet, witty, or bold...",
                  hintStyle: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey.shade500,
                  ),
                  border: InputBorder.none,
                  counterStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 10.sp,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            SizedBox(height: 16.h),

            // Actions: Send Note vs Just Like
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onJustLike();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      "Just Like",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      final note = _textController.text.trim();
                      Navigator.pop(context);
                      if (note.isNotEmpty) {
                        widget.onSendWithNote(note);
                      } else {
                        widget.onJustLike();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CraveColors.primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          PhosphorIcons.paperPlaneTilt(PhosphorIconsStyle.fill),
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          _textController.text.trim().isNotEmpty
                              ? "Send with Note"
                              : "Send Crave ❤️",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      width: 48.w,
      height: 48.h,
      color: Colors.grey.shade200,
      child: Icon(
        PhosphorIcons.user(PhosphorIconsStyle.regular),
        color: Colors.grey.shade400,
        size: 24.sp,
      ),
    );
  }
}
