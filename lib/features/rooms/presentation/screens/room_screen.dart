import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_conversation_screen.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/create_room.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/room_list_tile.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class RoomScreen extends StatefulWidget {
  static String path = "/roomscreen";

  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final roomCtrl = Get.put(RoomsController());
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (!subscriptionAccessCtrl.canAccessRoom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showError("The Room is available on Gold only.");
        Get.back();
      });
    }

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      roomCtrl.loadMoreRooms();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveRoundedAppBar(
        headerText: "The Room",
        subText:
            "Connect with like-minded individuals, and spark meaningful connections",
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 12.h),
            // Category Filter Bar
            _buildCategoryFilterBar(),
            SizedBox(height: 12.h),
            // Rooms List View (Paginated)
            Expanded(
              child: RefreshIndicator(
                color: CraveColors.dark_red,
                onRefresh: () => roomCtrl.getRooms(refresh: true),
                child: Obx(() {
                  if (roomCtrl.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: CraveColors.dark_red,
                      ),
                    );
                  }

                  List<ChatRoom> rooms = roomCtrl.chatRooms;

                  if (rooms.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 100.h),
                        Center(
                          child: Text(
                            "No rooms available in this category",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: rooms.length + (roomCtrl.isLoadingMore.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == rooms.length) {
                        return Padding(
                          padding: EdgeInsets.all(16.w),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: CraveColors.dark_red,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      }

                      final room = rooms[index];
                      return RoomListTile(
                        room: room,
                        onTap: () => _handleRoomTap(room),
                      );
                    },
                  );
                }),
              ),
            ),
            // Bottom Create Room Action Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CraveButton(
                onPressed: () {
                  NavigationService().push(page: CreateRoom.path);
                },
                text: "Create your own Room",
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilterBar() {
    return Obx(() {
      final categories = roomCtrl.categories;
      final selectedId = roomCtrl.selectedCategoryId.value;

      return Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length + 1,
          separatorBuilder: (context, index) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final isAll = index == 0;
            final isSelected = isAll
                ? selectedId == null
                : selectedId == categories[index - 1].id;

            final label = isAll ? "All Rooms" : categories[index - 1].name;
            final catId = isAll ? null : categories[index - 1].id;

            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: CraveColors.dark_red,
              backgroundColor: Colors.grey[200],
              showCheckmark: false,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              onSelected: (selected) {
                if (selected) {
                  roomCtrl.filterByCategory(catId);
                }
              },
            );
          },
        ),
      );
    });
  }

  _handleRoomTap(ChatRoom room) async {
    try {
      bool canEnter = room.isMember;
      if (!canEnter) {
        canEnter = await roomCtrl.joinRoom(room.id);
      }

      if (canEnter) {
        await NavigationService().push(
          page: GroupConversationScreen.path,
          arguments: {
            'channel': room.id,
            'roomName': room.roomName,
            'groupId': room.groupId,
            'roomAvatar': room.avatar,
            'memberCount': room.memberCount,
            'isAdmin': false,
          },
        );
        // Refresh the rooms list to update member counts
        roomCtrl.getRooms(refresh: true);
      }
    } catch (e) {
      print('Error joining room: $e');
    }
  }
}
