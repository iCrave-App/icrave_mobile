import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class MessageInputBar extends StatelessWidget {
  final TextEditingController textController;
  final Function(String) onSend;
  final VoidCallback onAttach;
  final VoidCallback onMicTap;
  final VoidCallback onEmojiTap;
  final Function(String) onTextChanged;

  const MessageInputBar(
      {required this.textController,
      required this.onSend,
      required this.onAttach,
      required this.onMicTap,
      required this.onEmojiTap,
      required this.onTextChanged});

  @override
  Widget build(BuildContext context) {
    RxBool showSendIcon = RxBool(false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 15),
      color: const Color(0xFFF9E8E8), // Light red background
      child: Obx(
        () => Row(
          children: [
            // Emoji Icon
            IconButton(
              icon: PhosphorIcon(PhosphorIcons.smiley(PhosphorIconsStyle.light),
                  color: CraveColors.dark_red),
              onPressed: onEmojiTap, // Add emoji picker functionality
            ),

            // Input Field
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: textController,
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty) {
                            onSend(value); // Trigger send callback
                            textController.clear(); // Clear input field
                          }
                        },
                        onChanged: (text) {
                          onTextChanged(text);
                          if (text.isNotEmpty) {
                            showSendIcon.value = true;
                          } else {
                            showSendIcon.value = false;
                          }
                        },
                        decoration: InputDecoration(
                            hintText: "Type Message",
                            border: InputBorder.none,
                            hintStyle: CraveTextStyles.body2(context)
                                .copyWith(color: Colors.grey[500])),
                      ),
                    ),
                    // Attach Icon (Camera)
                    if (!showSendIcon.value)
                      IconButton(
                        icon: PhosphorIcon(
                            PhosphorIcons.camera(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red),
                        onPressed: onAttach,
                      )
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8.0),

            // Microphone Icon
            showSendIcon.value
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
                          onSend(textController.text); // Trigger send callback
                          textController.clear(); // Clear input field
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
        ),
      ),
    );
  }
}
