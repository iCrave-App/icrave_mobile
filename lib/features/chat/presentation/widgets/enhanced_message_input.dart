import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/enhanced_message_controller.dart';

class EnhancedMessageInput extends StatelessWidget {
  final EnhancedMessageController controller;
  final VoidCallback? onSend;

  const EnhancedMessageInput({
    Key? key,
    required this.controller,
    this.onSend,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Typing indicator
          Obx(() {
            if (controller.typingStatus.value.isNotEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  controller.typingStatus.value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          
          // Upload progress indicator
          Obx(() {
            if (controller.isUploading.value) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: controller.uploadProgress.value,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Uploading... ${(controller.uploadProgress.value * 100).toInt()}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // Main input row
          Row(
            children: [
              // Attachment button
              IconButton(
                onPressed: () => _showAttachmentOptions(context),
                icon: const Icon(Icons.attach_file),
                tooltip: 'Attach file',
              ),
              
              // Text input field
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.chatController,
                          onChanged: controller.onTextInputChanged,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          maxLines: 4,
                          minLines: 1,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ),
                      // Emoji button
                      IconButton(
                        onPressed: () {
                          // Toggle emoji picker
                          controller.isEmojiVisible.toggle();
                        },
                        icon: const Icon(Icons.emoji_emotions_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Voice/Send button
              Obx(() {
                final hasText = controller.chatController.text.trim().isNotEmpty;
                
                if (controller.isRecording.value) {
                  return GestureDetector(
                    onTap: controller.stopRecording,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.stop,
                        color: Colors.white,
                      ),
                    ),
                  );
                }
                
                if (hasText) {
                  return GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                      ),
                    ),
                  );
                }
                
                return GestureDetector(
                  onLongPress: controller.startRecording,
                  onLongPressEnd: (_) => controller.stopRecording(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.mic,
                      color: Colors.white,
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final text = controller.chatController.text.trim();
    if (text.isNotEmpty) {
      controller.sendMessage(content: text);
      controller.chatController.clear();
      onSend?.call();
    }
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                controller.pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                controller.pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('File'),
              onTap: () {
                Navigator.pop(context);
                controller.pickFile();
              },
            ),
          ],
        ),
      ),
    );
  }
}