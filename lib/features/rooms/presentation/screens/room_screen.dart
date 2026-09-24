import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_conversation_screen.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/create_room.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/room_list_tile.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/live_stage_bottom_sheet.dart';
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
            _buildActiveStagesBanner(),
            SizedBox(height: 8.h),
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

  Widget _buildActiveStagesBanner() {
    if (!Get.isRegistered<LiveAudioController>()) {
      Get.put(LiveAudioController());
    }
    final liveCtrl = Get.find<LiveAudioController>();

    return Obx(() {
      final stages = liveCtrl.appWideActiveStages;
      if (stages.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2A0D18), Color(0xFF140D11)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: CraveColors.primaryColor.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: CraveColors.primaryColor.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF2A54),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "LIVE AUDIO",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    "Voices speaking in The Room right now",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ...stages.take(2).map((stage) {
              return Container(
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16.r,
                      backgroundImage: stage.hostAvatar.isNotEmpty
                          ? CachedNetworkImageProvider(stage.hostAvatar)
                          : null,
                      child: stage.hostAvatar.isEmpty
                          ? const Icon(Icons.mic, color: Colors.white, size: 16)
                          : null,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stage.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "${stage.roomName} • ${stage.listenersCount} listening",
                            style: TextStyle(
                              color: CraveColors.primaryColor,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final success = await liveCtrl.joinLiveStage(stage.roomId, stage.roomName);
                        if (success && context.mounted) {
                          LiveStageBottomSheet.show(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CraveColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Listen In",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    });
  }

  _handleRoomTap(ChatRoom room) async {
    try {
      await roomCtrl.joinRoom(room.id);
      NavigationService().push(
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
    } catch (e) {
      print('Error joining room: $e');
    }
  }
}
