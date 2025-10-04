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

  const MessageInputBar(
      {required this.textController,
      required this.onSend,
      required this.onAttach,
      required this.onMicTap,
      required this.onEmojiTap,
      required this.onTextChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 15),
      color: const Color(0xFFF9E8E8), // Light red background
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: textController,
        builder: (context, value, _) {
          final hasText = value.text.trim().isNotEmpty;

          return Row(
            children: [
              IconButton(
                icon: PhosphorIcon(
                    PhosphorIcons.smiley(PhosphorIconsStyle.light),
                    color: CraveColors.dark_red),
                onPressed: onEmojiTap,
              ),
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
                      if (!hasText)
                        IconButton(
                          icon: PhosphorIcon(
                              PhosphorIcons.camera(PhosphorIconsStyle.light),
                              color: CraveColors.dark_red),
                          onPressed: onAttach,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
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
      ),
    );
  }
}
