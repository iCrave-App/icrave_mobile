import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class MessageInputBar extends StatelessWidget {
  final TextEditingController textController;
  final Function(String) onSend;
  final VoidCallback onAttach;
  final VoidCallback onMicTap;
  final VoidCallback onEmojiTap;
  final Function(String) onTextChanged;
  final bool isRecording;
  final int recordingDuration;
  final VoidCallback? onCancelRecording;

  const MessageInputBar({
      required this.textController,
      required this.onSend,
      required this.onAttach,
      required this.onMicTap,
      required this.onEmojiTap,
      required this.onTextChanged,
      this.isRecording = false,
      this.recordingDuration = 0,
      this.onCancelRecording,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1.0,
          ),
        ),
      ),
      child: isRecording ? _buildRecordingUI(context) : _buildNormalUI(context),
    );
  }

  Widget _buildRecordingUI(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.h,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  'Recording ${_formatDuration(recordingDuration)}',
                  style: CraveTextStyles.body2(context).copyWith(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),
        GestureDetector(
          onTap: onMicTap,
          child: Container(
            width: 40.w,
            height: 40.h,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.stop, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildNormalUI(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: textController,
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Circular Plus Attachment Button
            GestureDetector(
              onTap: onAttach,
              child: Container(
                width: 38.w,
                height: 38.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF3F4F6),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIcons.plus(PhosphorIconsStyle.bold),
                    size: 18.sp,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),

            // Pill Input Field
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: textController,
                        maxLines: 4,
                        minLines: 1,
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            onSend(val);
                            textController.clear();
                            onTextChanged('');
                          }
                        },
                        onChanged: onTextChanged,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          hintStyle: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[500],
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                        ),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    // Emoji Smiley Button
                    GestureDetector(
                      onTap: onEmojiTap,
                      child: Padding(
                        padding: EdgeInsets.only(left: 6.w),
                        child: PhosphorIcon(
                          PhosphorIcons.smiley(PhosphorIconsStyle.regular),
                          color: CraveColors.dark_red,
                          size: 22.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8.w),

            // Send or Mic Button
            hasText
                ? GestureDetector(
                    onTap: () {
                      if (textController.text.trim().isNotEmpty) {
                        onSend(textController.text);
                        textController.clear();
                        onTextChanged('');
                      }
                    },
                    child: Container(
                      width: 38.w,
                      height: 38.h,
                      decoration: BoxDecoration(
                        color: CraveColors.dark_red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: CraveColors.dark_red.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIcons.paperPlaneRight(PhosphorIconsStyle.fill),
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: onMicTap,
                    child: Container(
                      width: 38.w,
                      height: 38.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIcons.microphone(PhosphorIconsStyle.fill),
                          color: CraveColors.dark_red,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
