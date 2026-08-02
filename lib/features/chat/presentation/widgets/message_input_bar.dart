import 'package:flutter/material.dart';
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
  final VoidCallback? onAiSparkTap;

  const MessageInputBar({
      required this.textController,
      required this.onSend,
      required this.onAttach,
      required this.onMicTap,
      required this.onEmojiTap,
      required this.onTextChanged,
      this.isRecording = false,
      this.recordingDuration = 0,
      this.onAiSparkTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 15),
      color: const Color(0xFFF9E8E8),
      child: isRecording ? _buildRecordingUI(context) : _buildNormalUI(context),
    );
  }

  Widget _buildRecordingUI(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Recording ${_formatDuration(recordingDuration)}',
                style: CraveTextStyles.body2(context).copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onMicTap,
          child: Container(
            width: 48.0,
            height: 48.0,
            decoration: const BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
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
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 8.0),
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Row(
                  children: [
                    if (onAiSparkTap != null)
                      IconButton(
                        icon: const Icon(Icons.auto_awesome, color: Colors.amber),
                        onPressed: onAiSparkTap,
                      ),
                    IconButton(
                      icon: PhosphorIcon(
                          PhosphorIcons.smiley(PhosphorIconsStyle.light),
                          color: CraveColors.dark_red),
                      onPressed: onEmojiTap,
                    ),
                    Expanded(
                      child: TextField(
                        controller: textController,
                        maxLines: 5,
                        minLines: 1,
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty) {
                            onSend(value);
                            textController.clear();
                            onTextChanged('');
                          }
                        },
                        onChanged: onTextChanged,
                        decoration: InputDecoration(
                            hintText: "Type Message",
                            border: InputBorder.none,
                            hintStyle: CraveTextStyles.body2(context)
                                .copyWith(color: Colors.grey[500])),
                      ),
                    ),
                    if (!hasText) ...[
                      IconButton(
                        icon: PhosphorIcon(
                            PhosphorIcons.paperclip(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red),
                        onPressed: onAttach,
                      ),
                      IconButton(
                        icon: PhosphorIcon(
                            PhosphorIcons.camera(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red),
                        onPressed: onAttach,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            hasText
                ? Container(
                    width: 48.0,
                    height: 48.0,
                    decoration: const BoxDecoration(
                      color: CraveColors.dark_red,
                      borderRadius: BorderRadius.all(Radius.circular(4.0)),
                    ),
                    child: IconButton(
                      icon: PhosphorIcon(
                          PhosphorIcons.paperPlaneRight(
                              PhosphorIconsStyle.fill),
                          color: CraveColors.white),
                      onPressed: () {
                        if (textController.text.trim().isNotEmpty) {
                          onSend(textController.text);
                          textController.clear();
                          onTextChanged('');
                        }
                      },
                    ),
                  )
                : GestureDetector(
                    onTap: onMicTap,
                    child: Container(
                      width: 48.0,
                      height: 48.0,
                      decoration: const BoxDecoration(
                        color: CraveColors.dark_red,
                        borderRadius: BorderRadius.all(Radius.circular(4.0)),
                      ),
                      child: PhosphorIcon(
                        PhosphorIcons.microphone(PhosphorIconsStyle.fill),
                        color: Colors.white,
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
