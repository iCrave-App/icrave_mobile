import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/presentation/controllers/message_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/crave_chat_app_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_bubble.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/message_input_bar.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/typing_indicator.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ConversationScreen extends StatefulWidget {
  static const String path = "/conversationscreen";
  final PotentialMatch userData = Get.arguments['userData'];

  ConversationScreen({Key? key}) : super(key: key);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with WidgetsBindingObserver {
  late PotentialMatch userData;
  ConversationController? _ctrl;
  bool isResolving = false;
  bool get _isKeyboardVisible => MediaQuery.of(context).viewInsets.bottom > 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    userData = Get.arguments["userData"];

    if (userData.profile.agoraUsername.trim().isEmpty) {
      isResolving = true;
      _resolveAgoraUsername();
    } else {
      _initConversation(userData.profile.agoraUsername);
      _fetchFreshProfile();
    }
  }

  void _applyProfileData(dynamic data) {
    if (data == null || data is! Map<String, dynamic>) return;
    final p = userData.profile;
    userData = userData.copyWith(
      distance: (data['distance'] is num)
          ? (data['distance'] as num).toInt()
          : userData.distance,
      profile: p.copyWith(
        firstName: (data['firstName']?.toString().isNotEmpty == true &&
                data['firstName'].toString().toLowerCase() != 'craver')
            ? data['firstName'].toString()
            : p.firstName,
        age: (data['age'] as num?)?.toInt() ?? p.age,
        address: (data['address']?.toString().isNotEmpty == true)
            ? data['address'].toString()
            : p.address,
        agoraUsername: (data['agoraUsername']?.toString().isNotEmpty == true)
            ? data['agoraUsername'].toString()
            : p.agoraUsername,
        bio: (data['bio']?.toString().isNotEmpty == true)
            ? data['bio'].toString()
            : p.bio,
        voiceBioUrl: (data['voiceBioUrl']?.toString().isNotEmpty == true)
            ? data['voiceBioUrl'].toString()
            : p.voiceBioUrl,
        voiceBioDuration: (data['voiceBioDuration'] as num?)?.toInt() ?? p.voiceBioDuration,
        isVerified: (data['isVerified'] as bool?) ?? p.isVerified,
        gender: data['gender']?.toString() ?? p.gender,
        objective: data['objective']?.toString() ?? p.objective,
        interests: data['interests'] is List ? (data['interests'] as List) : p.interests,
        physicalAppearance: data['physicalAppearance'] is List
            ? (data['physicalAppearance'] as List)
            : p.physicalAppearance,
        onboardingResponses: data['onboardingResponses'] is List
            ? (data['onboardingResponses'] as List)
            : p.onboardingResponses,
        pictures: (data['pictures'] is List && (data['pictures'] as List).isNotEmpty)
            ? (data['pictures'] as List).map((item) => Picture.fromJson(item)).toList()
            : p.pictures,
      ),
    );
  }

  Future<void> _fetchFreshProfile() async {
    final userId = userData.profile.id.isNotEmpty
        ? userData.profile.id
        : userData.matchUserId;

    if (userId.isEmpty || !Get.isRegistered<MatchesService>()) return;

    try {
      final matchesService = Get.find<MatchesService>();
      final res = await matchesService.getUserProfile(userId);
      if (res.isSuccess && res.data != null && mounted) {
        setState(() {
          _applyProfileData(res.data);
        });
        if (Get.isRegistered<ChatController>()) {
          Get.find<ChatController>().registerMatchProfile(userData);
        }
      }
    } catch (e) {
      log('Could not refresh match profile in ConversationScreen: $e', name: 'ConversationScreen');
    }
  }

  void _initConversation(String channelId) {
    if (Get.isRegistered<ConversationController>()) {
      Get.delete<ConversationController>();
    }
    String finalChannelId = channelId.trim();
    if (finalChannelId.isEmpty) {
      finalChannelId = userData.profile.agoraUsername.trim();
    }
    final recUserId = userData.profile.id.isNotEmpty
        ? userData.profile.id
        : userData.matchUserId;
    if (finalChannelId.isEmpty) {
      finalChannelId = recUserId;
    }

    _ctrl = Get.put(ConversationController(
      channelId: finalChannelId,
      recipientUserId: recUserId,
    ));
    if (mounted) {
      setState(() {});
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<ChatController>()) {
        final chatCtrl = Get.find<ChatController>();
        chatCtrl.cacheProfile(userData);
        chatCtrl.registerMatchProfile(userData);
      }
      final initialText = Get.arguments != null ? Get.arguments['initialText'] as String? : null;
      final autoSend = Get.arguments != null ? (Get.arguments['autoSend'] as bool? ?? false) : false;
      if (initialText != null && initialText.isNotEmpty) {
        if (autoSend) {
          _ctrl?.sendMessage(content: initialText);
        } else {
          _ctrl?.chatController.text = initialText;
        }
      }
    });
  }

  Future<void> _resolveAgoraUsername() async {
    final userId = userData.profile.id.isNotEmpty
        ? userData.profile.id
        : userData.matchUserId;

    if (userId.isNotEmpty && Get.isRegistered<MatchesService>()) {
      try {
        final matchesService = Get.find<MatchesService>();
        final res = await matchesService.getUserProfile(userId);
        if (res.isSuccess && res.data != null) {
          _applyProfileData(res.data);
          final resolvedAgoraUsername = userData.profile.agoraUsername.trim();
          if (resolvedAgoraUsername.isNotEmpty) {
            _initConversation(resolvedAgoraUsername);
            if (mounted) {
              setState(() {
                isResolving = false;
              });
            }
            return;
          }
        }
      } catch (e) {
        log('Error resolving agoraUsername in ConversationScreen: $e', name: 'ConversationScreen');
      }
    }

    _initConversation(userData.profile.agoraUsername);
    if (mounted) {
      setState(() {
        isResolving = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).viewInsets.bottom > 0) {
        _ctrl?.hideEmojiPicker();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isResolving || _ctrl == null) {
      return Scaffold(
        appBar: CraveChatAppBar(
          isOnline: true,
          userData: userData,
          controller: _ctrl,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final ConversationController ctrl = _ctrl!;
    final remainingHours = Get.arguments != null && Get.arguments['remainingHours'] is int
        ? Get.arguments['remainingHours'] as int
        : 36;

    return Scaffold(
      appBar: CraveChatAppBar(
        isOnline: true,
        userData: userData,
        controller: ctrl,
      ),
      body: Column(
        children: [
          // 48-Hour Urgency Banner (visible only before first message is sent)
          Obx(() {
            if (ctrl.messages.isEmpty) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFF9500).withOpacity(0.12),
                      CraveColors.primaryColor.withOpacity(0.12),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: CraveColors.primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIcons.hourglass(PhosphorIconsStyle.fill),
                      color: const Color(0xFFFF3B30),
                      size: 15.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      "Match expires in ${remainingHours}h. Break the ice before it melts!",
                      style: TextStyle(
                        color: const Color(0xFF8A1E35),
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5.sp,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              if (scrollNotification is ScrollUpdateNotification &&
                  scrollNotification.metrics.pixels <= 100) {
                ctrl.loadMoreMessages();
              }
              return false;
            },
            child: Container(),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                FocusScope.of(context).unfocus();
                ctrl.hideEmojiPicker();
              },
              child: Obx(() {
                final typingCount = ctrl.isOtherUserTyping.value ? 1 : 0;
                final totalItems = ctrl.messages.length + typingCount + 1; // +1 for top celebration chip
                return ListView.builder(
                  reverse: true,
                  itemCount: totalItems,
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  itemBuilder: (context, index) {
                    if (index == 0 && ctrl.isOtherUserTyping.value) {
                      return TypingIndicator(userName: userData.profile.firstName);
                    }
                    if (index == totalItems - 1) {
                      return _buildCelebrationHeader();
                    }
                    final messageIndex = ctrl.isOtherUserTyping.value ? index - 1 : index;
                    return MessageBubble(message: ctrl.messages[messageIndex]);
                  },
                );
              }),
            ),
          ),
          Obx(() {
            if (ctrl.isBlockedByMe.value) {
              return SafeArea(
                top: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  color: Colors.red.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.block, color: Colors.red.shade700, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You have blocked ${userData.profile.firstName}. They can no longer message you.',
                          style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final chatCtrl = Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
            final isChatReq = chatCtrl?.isChatRequest(userData.profile.agoraUsername, userData) ?? false;
            final hasIncoming = ctrl.messages.any((m) => m.direction == app_msg.MessageDirection.RECEIVE);

            if (isChatReq && hasIncoming) {
              return SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${userData.profile.firstName} sent you a message request.",
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "Accept to reply. They won't know you've seen it until you accept.",
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 38.h,
                              child: OutlinedButton(
                                onPressed: () async {
                                  final agoraU = userData.profile.agoraUsername;
                                  if (chatCtrl != null) {
                                    await chatCtrl.declineChatRequest(agoraU);
                                  }
                                  Get.back();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red.shade600,
                                  side: BorderSide(color: Colors.red.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                ),
                                child: Text(
                                  "Decline",
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: SizedBox(
                              height: 38.h,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final agoraU = userData.profile.agoraUsername;
                                  if (chatCtrl != null) {
                                    await chatCtrl.acceptChatRequest(agoraU, userData.profile.id);
                                  }
                                  setState(() {});
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CraveColors.dark_red,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                ),
                                child: Text(
                                  "Accept",
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                                ),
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

            final shouldShowEmojiPicker =
                ctrl.isEmojiVisible.value && !_isKeyboardVisible;
            return SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() => MessageInputBar(
                    textController: ctrl.chatController,
                    onEmojiTap: () => ctrl.showEmojiPicker(ctrl.chatController),
                    onSend: (text) => ctrl.sendMessage(content: text),
                    onAttach: ctrl.pickFile,
                    onMicTap: ctrl.toggleRecording,
                    onTextChanged: ctrl.onTextInputChanged,
                    isRecording: ctrl.isRecording.value,
                    recordingDuration: ctrl.recordingDuration.value,
                  )),
                  if (shouldShowEmojiPicker)
                    SizedBox(
                      height: 250,
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) {
                          final newText =
                              ctrl.chatController.text + emoji.emoji;
                          ctrl.chatController
                            ..text = newText
                            ..selection = TextSelection.fromPosition(
                              TextPosition(offset: newText.length),
                            );
                          ctrl.onTextInputChanged(newText);
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCelebrationHeader() {
    final chatCtrl = Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
    final isChatReq = chatCtrl?.isChatRequest(userData.profile.agoraUsername, userData) ?? false;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      alignment: Alignment.center,
      child: Column(
        children: [
          // Celebratory "You matched! ❤️" or "Message Request 💬" pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: CraveColors.dark_red.withOpacity(0.2),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isChatReq ? "Message Request 💬" : "You matched! ❤️",
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: CraveColors.dark_red,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          // Clean date separator
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              "Today",
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
