import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/chat/data/new_message.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/profile_item.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/white_button.dart';

class ChatScreen extends StatefulWidget {
  static String path = "/chatscreen";

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, String>> profiles = [
    {'name': 'My Likes', 'image': '${CraveConstants.baseImg}/sampleImg.png'},
    {'name': 'Debby Roy', 'image': '${CraveConstants.baseImg}/sampleImg.png'},
    {'name': 'Debby Roy', 'image': '${CraveConstants.baseImg}/sampleImg.png'},
    {'name': 'Debby Roy', 'image': '${CraveConstants.baseImg}/sampleImg.png'},
    {'name': 'Search', 'image': '', 'icon': 'search'},
  ];

  List<NewMessage> messages = [
    NewMessage(
      profileImage: '${CraveConstants.baseImg}/sampleImg.png',
      name: 'Debby Roy',
      text: 'How about vacation???',
      timestamp: '01-01-2025',
      isRead: true,
    ),
    NewMessage(
      profileImage: '${CraveConstants.baseImg}/sampleImg.png',
      name: 'John Doe',
      text: 'Let\'s catch up tomorrow!',
      timestamp: '02-01-2025',
      isRead: false,
    ),
    NewMessage(
      profileImage: '${CraveConstants.baseImg}/sampleImg.png',
      name: 'Alice Johnson',
      text: 'Can we schedule a meeting?',
      timestamp: '03-01-2025',
      isRead: true,
    ),
    NewMessage(
      profileImage: '${CraveConstants.baseImg}/sampleImg.png',
      name: 'Bob Smith',
      text: 'I sent you the documents.',
      timestamp: '04-01-2025',
      isRead: false,
    ),
    NewMessage(
      profileImage: '${CraveConstants.baseImg}/sampleImg.png',
      name: 'Clara Williams',
      text: 'Happy New Year!',
      timestamp: '01-01-2025',
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    RxBool showSearch = RxBool(false);

    return Scaffold(
      appBar: CraveRoundedAppBar(
        "Let’s Talk",
        subText: "Get real, get connected, and find your perfect crave",
        appBarWidget: SizedBox(width:125.w, height: 30.h,
            child: CraveWhiteButton(onPressed: (){
              NavigationService().push(page: RoomScreen.path);
            }, text: "Join Room")),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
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
          SizedBox(
            height: 90.h,
            child: ListView.builder(
              itemBuilder: (context, index) {
                Map<String, String> profile = profiles[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: Obx(() => ProfileItem(
                      onTap: () {
                        selectedIndex.value = index;
                        print("selected value index ${selectedIndex.value}");
                      },
                      name: profile['name']!,
                      imagePath: profile['image']!,
                      isSearch: profile.containsKey('icon'),
                      isSelected: selectedIndex.value == index)),
                );
              },
              itemCount: profiles.length,
              scrollDirection: Axis.horizontal,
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
        SizedBox(
          height: 250.h,
          child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                NewMessage messg = messages[index];
                return messageWidget(messg.profileImage, messg.isRead,
                    messg.timestamp, messg.name, messg.text);
              }),
        ),
      ],
    );
  }

  messageWidget(String asset, bool isRead, String timestamp, String name,
      String message) {
    return InkWell(
      splashColor: CraveColors.reddish_orange,
      onTap: () {
        NavigationService().push(page: ConversationScreen.path);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16.r,
              backgroundImage: AssetImage(asset),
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
                        name,
                        style: CraveTextStyles.body1(context).copyWith(
                          fontSize: 12.sp,
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      Text(
                        timestamp,
                        style: CraveTextStyles.body2(context).copyWith(
                          fontSize: 10.sp,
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
                          fontSize: 10.sp,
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
