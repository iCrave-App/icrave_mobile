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

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {});
    /*
      NavigationService().push(
        page: ConversationScreen.path,
        arguments: {
          'channel': "DEMO_CHANNEL_ID",
          //'userData': "" //PotentialMatch(),
        },
      );

       */

    /*

      NavigationService().push(
        page: VideoOngoingScreen.path,
        arguments: {
          // 'channel': "DEMO_CHANNEL_ID",
          //'userData': "" //PotentialMatch(),
        },
      );



       */

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    RxBool showSearch = RxBool(false);

    return Scaffold(
      appBar: CraveRoundedAppBar(
        "Let’s Talk",
        subText: "Get real, get connected, and find your perfect crave",
        appBarWidget: SizedBox(
          width: 125.w,
          height: 30.h,
          child: CraveWhiteButton(
              onPressed: () {
                NavigationService().push(page: RoomScreen.path);
              },
              text: "Join Room"),
        ),
      ),
      body: Obx(() {
        return ctrl.isLoading.value
            ? Center(child: HeartBeatAnimation())
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 20.h,
                      ),
                      showSearch.value ? Container() : newCraves(),
                      allMessages(),
                    ],
                  ),
                ),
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
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Obx(() => ProfileItem(
                              onTap: () {
                                selectedIndex.value = index;
                                NavigationService().push(
                                  page: ConversationScreen.path,
                                  arguments: {
                                    'userData': profile,
                                  },
                                );
                              },
                              name: profile.profile.firstName!,
                              imagePath: profile.profile.pictures.first.url!,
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
    return Column(
      children: [
        SizedBox(
          height: 20.h,
        ),
        Row(
          children: [
            SvgPicture.asset("${CraveConstants.baseSvg}/chat_circle.svg"),
            SizedBox(
              width: 6.w,
            ),
            Text(
              "All Messages",
              style: CraveTextStyles.body2(context)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        SizedBox(
          height: 10.h,
        ),
        Obx(
          () => SizedBox(
            height: 220.h,
            child: ctrl.convThreads.isEmpty || ctrl.potentialMatches.isEmpty
                ? const ICraveEmptyState(
                    message: "No Messages Yet",
                    subMessage: "",
                  )
                :
            ListView.builder(
                    itemCount: ctrl.chatThreads.length,
                    itemBuilder: (context, index) {
                      Map<String, dynamic> threadData = ctrl.chatThreads[index];
                      return messageWidget(
                        conv: threadData["conversation"],
                        pm: threadData['pm'],
                        isRead: threadData['isRead'],
                        timestamp: threadData['timestamp'],
                        message: threadData['message'],
                      );
                    }),
          ),
        )
      ],
    );
  }

  messageWidget(
      {required ChatConversation conv,
      required PotentialMatch pm,
      required bool isRead,
      required String timestamp,
      required String message}) {
    return InkWell(
      splashColor: CraveColors.dark_red,
      onTap: () {
        NavigationService().push(
          page: ConversationScreen.path,
          arguments: {

            'userData': pm,
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16.r,
              backgroundImage:
                  CachedNetworkImageProvider(pm.profile.pictures.first.url),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        pm.profile.firstName,
                        style: CraveTextStyles.body1(context).copyWith(
                          fontSize: 14.sp,
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      Text(
                        timestamp,
                        style: CraveTextStyles.body2(context).copyWith(
                          fontSize: 12.sp,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        message,
                        style: CraveTextStyles.body1(context).copyWith(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SvgPicture.asset(
                        isRead
                            ? "${CraveConstants.baseSvg}/Checks.svg"
                            : "${CraveConstants.baseSvg}/Check.svg",
                        width: 15.w,
                        height: 15.h,
                      )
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
