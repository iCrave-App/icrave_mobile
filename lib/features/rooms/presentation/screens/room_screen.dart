import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_conversation_screen.dart';
import 'package:icrave_mobile/features/rooms/data/room.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/create_room.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/room_card.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/render_crave_chips.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../chat/presentation/controllers/group_conversation_controller.dart';

class RoomScreen extends StatefulWidget {
  static String path = "/roomscreen";

  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final roomCtrl = Get.put(RoomsController());

  List<String> rooms = [
    "For you",
    "Trending",
    "Hot Topics",
    "Football",
    "Comedy"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveRoundedAppBar(
        "The Room",
        subText:
            "Connect with like-minded individuals, and spark meaningful connections",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              SizedBox(height: 10.h),

              // Chips at the top
              RenderCraveChips(itemList: rooms),

              SizedBox(height: 30.h),

              // 🔹 Wrap only the displayRooms section with Obx
              Obx(() {
                List<ChatRoom> myRooms = roomCtrl.chatRooms;

                if (myRooms.isEmpty) {
                  return const Center(
                    child: Text(
                      "No rooms available",
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return displayRooms(myRooms);
              }),

              SizedBox(height: 90.h),

              // Button at the bottom
              CraveButton(
                onPressed: () {
                  NavigationService().push(page: CreateRoom.path);
                },
                text: "Create your own Room",
              ),
            ],
          ),
        ),
      ),
    );
  }

  displayRooms(List<ChatRoom> chatRooms) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns
        mainAxisSpacing: 10, // Vertical spacing between items
        crossAxisSpacing: 10, // Horizontal spacing between items
        childAspectRatio: 1, // Square items (adjust based on your design needs)
      ),
      itemCount: chatRooms.length, // Essential for finite item count
      itemBuilder: (context, index) {
        final room = chatRooms[index];
        return RoomCard(
          title: room.roomName,
          cravers: 10, // Consider making this dynamic if possible
          iconUrl: room.avatar,
          onTap: () async {
            // print("Joining room");
            // await roomCtrl.joinRoom(room.id);
            // print("Joined room????");
         await   _handleRoomTap(room);
          }, // Add actual tap handler
          width: 150.w,
          height: 150.h,
        );
      },
    );
  }

  _handleRoomTap(ChatRoom room) async {
    try {
      print('🏠 Attempting to join room: ${room.roomName} (ID: ${room.id})');

      await roomCtrl.joinRoom(room.id);

      _cleanupExistingControllers();

      //  print('Selected room: ${room.roomName}');
      // NavigationService().push(
      //   page: GroupConversationScreen.path,
      //   arguments: {
      //     'channel': room.id,
      //     'roomName' : room.roomName,
      //     'groupId' : room.groupId,
      //     //'userData': "" //PotentialMatch(),
      //   },
      // );
      // print('Selected room: ${room.roomName}');
      NavigationService().push(
        page: GroupConversationScreen.path,
        arguments: {
          'channel': room.id,
          'roomName': room.roomName,
          'groupId': room.groupId,
        },
      );
    } catch (e) {
      print('❌ Error joining room: $e');
    }
  }


    void _cleanupExistingControllers() {
    try {
      // Delete any existing GroupConversationController instances
      // GetX will handle finding and disposing existing controllers
      Get.delete<GroupConversationController>(force: true);
      print('🧹 Cleaned up existing controllers');
    } catch (e) {
      print('⚠️ Error cleaning up controllers: $e');
    }
  }

}
