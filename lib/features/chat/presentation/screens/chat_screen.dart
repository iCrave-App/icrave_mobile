import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/data/new_message.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/profile_item.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/empty_potential_matches.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/white_button.dart';

class ChatScreen extends StatefulWidget {
  static String path = "/chatscreen";

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatController ctrl = Get.put(ChatController());
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveRoundedAppBar(
        headerText: "Let's Talk",
        subText: "Get real, get connected, and find your perfect crave",
        appBarWidget: Obx(
          () => subscriptionAccessCtrl.hasPaidAccess.value
              ? SizedBox(
                  width: 125.w,
                  height: 30.h,
                  child: CraveWhiteButton(
                      onPressed: () {
                        NavigationService().push(page: RoomScreen.path);
                      },
                      text: "Join Room"),
                )
              : const SizedBox.shrink(),
        ),
      ),
      body: Obx(() {
        if (ctrl.loadingData.value || ctrl.isLoading.value) {
          return Center(child: HeartBeatAnimation());
        }

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: CraveColors.dark_red,
                onRefresh: () async {
                  await ctrl.loadInitialData();
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Container(
                      color: Colors.white,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 9.h),
                        child: newCraves(),
                      ),
                    ),
                    allMessages(),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  newCraves() {
    RxInt? selectedIndex = RxInt(-1);
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "New Craves",
            style: CraveTextStyles.body2(context)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(
            height: 11.h,
          ),
          Obx(
            () => ctrl.potentialMatches.isEmpty
                ? Container(
                    width: double.infinity,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                              height: 140.h,
                              child: const ICraveEmptyState(
                                message: "No Matches Yet",
                                subMessage: "",
                              ))
                        ]))
                : SizedBox(
                    height: 100.h,
                    child: ListView.builder(
                      itemBuilder: (context, index) {
                        PotentialMatch profile = ctrl.potentialMatches[index];
                        final imagePath = profile.profile.pictures.isNotEmpty
                            ? (profile.profile.pictures.first.url ?? '')
                            : '';
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Obx(() => ProfileItem(
                              onTap: () {
                                selectedIndex.value = index;
                                ctrl.potentialMatches.removeWhere((match) =>
                                    match.profile.agoraUsername ==
                                    profile.profile.agoraUsername);
                                NavigationService().push(
                                  page: ConversationScreen.path,
                                  arguments: {
                                    'userData': profile,
                                  },
                                );
                              },
                              name: profile.profile.firstName!,
                              imagePath: imagePath,
                              isSelected: selectedIndex.value == index)),
                        );
                      },
                      itemCount: ctrl.potentialMatches.length,
                      scrollDirection: Axis.horizontal,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  allMessages() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                SvgPicture.asset("${CraveConstants.baseSvg}/chat_circle.svg"),
                SizedBox(width: 8.w),
                Text(
                  "Recent Chats",
                  style: CraveTextStyles.body2(context)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Obx(() {
            final threads = ctrl.chatThreads;
            return threads.isEmpty
                ? Container(
                    height: 200.h,
                    child: const Center(
                      child: ICraveEmptyState(
                        message: "No Messages Yet",
                        subMessage: "",
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: threads.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: Colors.grey[200],
                      indent: 72.w,
                    ),
                    itemBuilder: (context, index) {
                      final threadData = threads[index];
                      return messageWidget(
                        conv: threadData["conversation"],
                        pm: threadData['pm'],
                        isRead: threadData['isRead'],
                        timestamp: threadData['timestamp'],
                        message: threadData['message'],
                      );
                    },
                  );
          })
        ],
      ),
    );
  }

  messageWidget(
      {required ChatConversation conv,
      required PotentialMatch pm,
      required bool isRead,
      required String timestamp,
      required String message}) {
    final avatarUrl = pm.profile.pictures.isNotEmpty
        ? (pm.profile.pictures.first.url ?? '')
        : '';
    return InkWell(
      onTap: () {
        NavigationService().push(
          page: ConversationScreen.path,
          arguments: {
            'userData': pm,
          },
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28.r,
              backgroundColor: CraveColors.dark_red.withOpacity(0.1),
              backgroundImage: avatarUrl.isNotEmpty
                  ? CachedNetworkImageProvider(avatarUrl)
                  : null,
              child: avatarUrl.isNotEmpty
                  ? null
                  : Icon(
                      Icons.person,
                      color: CraveColors.dark_red.withOpacity(0.6),
                    ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pm.profile.firstName,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            timestamp,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: isRead
                                  ? Colors.grey[500]
                                  : CraveColors.dark_red,
                              fontWeight:
                                  isRead ? FontWeight.normal : FontWeight.w500,
                            ),
                          ),
                          if (!isRead) ...[
                            SizedBox(width: 8.w),
                            Container(
                              width: 20.w,
                              height: 20.h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: CraveColors.dark_red,
                              ),
                              child: Center(
                                child: Text(
                                  '1',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          message,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                            fontWeight:
                                isRead ? FontWeight.normal : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      SvgPicture.asset(
                        isRead
                            ? "${CraveConstants.baseSvg}/Checks.svg"
                            : "${CraveConstants.baseSvg}/Check.svg",
                        width: 16.w,
                        height: 16.h,
                        colorFilter: ColorFilter.mode(
                          isRead ? Colors.grey[400]! : CraveColors.dark_red,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
