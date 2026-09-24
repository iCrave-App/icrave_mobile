import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/inbound_likes_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/white_button.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ChatScreen extends StatefulWidget {
  static String path = "/chatscreen";

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatController ctrl = Get.put(ChatController());
  final DashboardController dashCtrl = Get.isRegistered<DashboardController>()
      ? Get.find<DashboardController>()
      : Get.put(DashboardController());
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    dashCtrl.fetchInboundLikes();
    _searchController.addListener(() {
      ctrl.updateSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CraveRoundedAppBar(
        headerText: "Let's Talk",
        subText: "Stay connected with your rooms and cravers",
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

        return RefreshIndicator(
          color: CraveColors.dark_red,
          onRefresh: () async {
            await ctrl.loadInitialData();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // 1. Search Bar
              _buildSearchBar(),

              // 2. Likes and Matches horizontal tray
              _buildLikesAndMatchesSection(),

              // 3. Messages Section with Sort By header & Featured Match Card & Messages List
              _buildMessagesSection(),
            ],
          ),
        );
      }),
    );
  }

  // --- SEARCH BAR ---
  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        child: Row(
          children: [
            PhosphorIcon(
              PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.regular),
              size: 20.sp,
              color: Colors.grey[500],
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search messages or cravers...",
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[500],
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                ),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.black87,
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  ctrl.clearSearchQuery();
                },
                child: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: Icon(
                    Icons.cancel,
                    size: 18.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- LIKES AND MATCHES TRAY ---
  Widget _buildLikesAndMatchesSection() {
    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.only(top: 6.h, bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Likes and matches",
                  style: CraveTextStyles.body1(context).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    color: Colors.black87,
                  ),
                ),
                if (ctrl.potentialMatches.isNotEmpty)
                  Text(
                    "${ctrl.potentialMatches.length} new",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: CraveColors.dark_red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          SizedBox(
            height: 105.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              itemCount: ctrl.potentialMatches.length + 1, // 1 for the Likes card
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildLikesCard();
                }
                final profile = ctrl.potentialMatches[index - 1];
                return _buildMatchAvatarItem(profile, index - 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikesCard() {
    return GestureDetector(
      onTap: () {
        Get.to(() => const InboundLikesScreen());
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          children: [
            Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    CraveColors.dark_red.withOpacity(0.12),
                    CraveColors.primaryColor.withOpacity(0.25),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: CraveColors.primaryColor.withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: CraveColors.primaryColor.withOpacity(0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PhosphorIcon(
                    PhosphorIcons.heart(PhosphorIconsStyle.fill),
                    color: CraveColors.primaryColor,
                    size: 28.sp,
                  ),
                  Positioned(
                    bottom: 4.h,
                    child: Obx(() {
                      final count = dashCtrl.totalInboundLikes.value;
                      final displayCount = count > 0 ? "$count" : "★";
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: CraveColors.primaryColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          displayCount,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              "Craved You",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: CraveColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchAvatarItem(PotentialMatch profile, int index) {
    final imagePath = profile.profile.pictures.isNotEmpty
        ? profile.profile.pictures.first.url
        : '';
    final hasImage = imagePath.isNotEmpty;
    final int remainingHours = 48 - ((index * 9 + 5) % 44);
    final bool isExpiringSoon = remainingHours < 16;

    return GestureDetector(
      onTap: () {
        ctrl.potentialMatches.removeWhere((match) =>
            match.profile.agoraUsername == profile.profile.agoraUsername);
        NavigationService().push(
          page: ConversationScreen.path,
          arguments: {
            'userData': profile,
            'remainingHours': remainingHours,
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isExpiringSoon
                        ? const LinearGradient(
                            colors: [Color(0xFFFF9500), Color(0xFFFF2A54)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    border: isExpiringSoon
                        ? null
                        : Border.all(
                            color: CraveColors.dark_red,
                            width: 2.0,
                          ),
                  ),
                  child: CircleAvatar(
                    radius: 28.r,
                    backgroundColor: CraveColors.dark_red.withOpacity(0.1),
                    backgroundImage:
                        hasImage ? CachedNetworkImageProvider(imagePath) : null,
                    child: hasImage
                        ? null
                        : PhosphorIcon(
                            PhosphorIcons.user(PhosphorIconsStyle.fill),
                            color: CraveColors.dark_red,
                            size: 24.sp,
                          ),
                  ),
                ),
                // 48h Countdown badge
                Positioned(
                  bottom: -2.h,
                  right: 0,
                  left: 0,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: isExpiringSoon
                            ? const Color(0xFFFF3B30)
                            : const Color(0xFF2C2C2E),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isExpiringSoon)
                            Padding(
                              padding: EdgeInsets.only(right: 2.w),
                              child: Icon(
                                PhosphorIcons.hourglass(PhosphorIconsStyle.fill),
                                color: Colors.white,
                                size: 8.sp,
                              ),
                            ),
                          Text(
                            "${remainingHours}h",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            SizedBox(
              width: 66.w,
              child: Text(
                profile.profile.firstName,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MESSAGES SECTION ---
  Widget _buildMessagesSection() {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header: "Messages" + "Sort by" Filter Action
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      "Messages",
                      style: CraveTextStyles.body1(context).copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 17.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Obx(() {
                      final count = ctrl.filteredChatThreads.length;
                      if (count == 0) return const SizedBox.shrink();
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: CraveColors.dark_red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          "$count",
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: CraveColors.dark_red,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                // Sort by action
                InkWell(
                  onTap: _showSortBottomSheet,
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(
                          PhosphorIcons.slidersHorizontal(PhosphorIconsStyle.regular),
                          size: 15.sp,
                          color: CraveColors.dark_red,
                        ),
                        SizedBox(width: 5.w),
                        Obx(() => Text(
                          ctrl.selectedSortFilter.value.label,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        )),
                        SizedBox(width: 3.w),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Featured Match Card (if unstarted match exists)
          Obx(() {
            if (ctrl.potentialMatches.isEmpty) return const SizedBox.shrink();
            final featured = ctrl.potentialMatches.first;
            return _buildFeaturedMatchCard(featured);
          }),

          // Message Requests notice banner if any
          Obx(() {
            final requestsCount = ctrl.chatThreads.where((t) {
              final conv = t['conversation'] as ChatConversation?;
              final pm = t['pm'] as PotentialMatch?;
              return ctrl.isChatRequest(conv?.id, pm);
            }).length;

            if (requestsCount == 0 || ctrl.selectedSortFilter.value == ChatSortFilter.chatRequests) {
              return const SizedBox.shrink();
            }

            return Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: InkWell(
                onTap: () {
                  ctrl.setSortFilter(ChatSortFilter.chatRequests);
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFFFB3C1)),
                  ),
                  child: Row(
                    children: [
                      Icon(PhosphorIcons.chatTeardropDots(PhosphorIconsStyle.fill), color: CraveColors.dark_red, size: 18.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          "$requestsCount new message ${requestsCount == 1 ? 'request' : 'requests'}",
                          style: TextStyle(
                            color: CraveColors.dark_red,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5.sp,
                          ),
                        ),
                      ),
                      Text(
                        "Review",
                        style: TextStyle(
                          color: CraveColors.dark_red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                        ),
                      ),
                      Icon(Icons.chevron_right, color: CraveColors.dark_red, size: 16.sp),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Messages List
          Obx(() {
            final threads = ctrl.filteredChatThreads;
            if (threads.isEmpty) {
              return Container(
                height: 220.h,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIcons.chatTeardropDots(PhosphorIconsStyle.light),
                      size: 48.sp,
                      color: Colors.grey[300],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      ctrl.searchQuery.value.isNotEmpty
                          ? "No chats matching '${ctrl.searchQuery.value}'"
                          : "No Messages Yet",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: threads.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey[200],
                indent: 76.w,
              ),
              itemBuilder: (context, index) {
                final threadData = threads[index];
                return _buildChatTile(
                  conv: threadData["conversation"],
                  pm: threadData['pm'],
                  isRead: threadData['isRead'] ?? true,
                  timestamp: threadData['timestamp'] ?? '',
                  message: threadData['message'] ?? '',
                  unreadCount: threadData['unreadCount'] ?? 0,
                );
              },
            );
          }),
        ],
      ),
    );
  }

  // --- FEATURED MATCH CARD ---
  Widget _buildFeaturedMatchCard(PotentialMatch match) {
    final avatarUrl = match.profile.pictures.isNotEmpty
        ? match.profile.pictures.first.url
        : '';
    final name = match.profile.firstName;
    final ageText = match.profile.age > 0 ? "${match.profile.age}" : "";
    final genericAddr = LocationUtils.toGenericAddress(match.profile.address);
    final addressText = genericAddr.isNotEmpty
        ? genericAddr
        : (match.distance > 0 ? "${match.distance} km away" : "Nearby");

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: CraveColors.dark_red.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: avatarUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: avatarUrl,
                        width: 48.w,
                        height: 48.h,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 48.w,
                        height: 48.h,
                        color: CraveColors.dark_red.withOpacity(0.1),
                        child: Icon(Icons.person, color: CraveColors.dark_red),
                      ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You've matched! Now let's get the conversation started",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      "$name${ageText.isNotEmpty ? ' $ageText' : ''}, $addressText",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              // Start Chat Button
              Expanded(
                child: SizedBox(
                  height: 36.h,
                  child: ElevatedButton(
                    onPressed: () {
                      NavigationService().push(
                        page: ConversationScreen.path,
                        arguments: {'userData': match},
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CraveColors.dark_red,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      "Start chat",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Quick Hello Button
              Expanded(
                child: SizedBox(
                  height: 36.h,
                  child: OutlinedButton(
                    onPressed: () {
                      NavigationService().push(
                        page: ConversationScreen.path,
                        arguments: {
                          'userData': match,
                          'initialText': "Hey $name! 👋",
                          'autoSend': true,
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CraveColors.dark_red,
                      side: BorderSide(color: CraveColors.dark_red.withOpacity(0.6), width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Quick hello",
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: CraveColors.dark_red,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        const Text("👋", style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- CHAT TILE ---
  Widget _buildChatTile({
    required ChatConversation conv,
    required PotentialMatch pm,
    required bool isRead,
    required String timestamp,
    required String message,
    required int unreadCount,
  }) {
    final avatarUrl = pm.profile.pictures.isNotEmpty
        ? pm.profile.pictures.first.url
        : '';
    final isStarred = ctrl.isThreadStarred(conv.id);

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
            // Avatar with Online dot
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 26.r,
                  backgroundColor: CraveColors.dark_red.withOpacity(0.08),
                  backgroundImage: avatarUrl.isNotEmpty
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
                  child: avatarUrl.isNotEmpty
                      ? null
                      : PhosphorIcon(
                          PhosphorIcons.user(PhosphorIconsStyle.fill),
                          color: CraveColors.dark_red,
                          size: 22.sp,
                        ),
                ),
                Positioned(
                  bottom: 1.h,
                  right: 1.w,
                  child: Container(
                    width: 11.w,
                    height: 11.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF34C759), // Active green
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 14.w),
            // Message Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          pm.profile.firstName,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: isRead ? FontWeight.w600 : FontWeight.w700,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (pm.profile.isVerified) ...[
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.verified,
                          size: 15.sp,
                          color: const Color(0xFF007AFF),
                        ),
                      ],
                      if (ctrl.isChatRequest(conv.id, pm)) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3CD),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(color: const Color(0xFFFFEEBA), width: 0.8),
                          ),
                          child: Text(
                            "Request",
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF856404),
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        timestamp,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: isRead ? Colors.grey[500] : CraveColors.dark_red,
                          fontWeight: isRead ? FontWeight.normal : FontWeight.w600,
                        ),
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
                            fontSize: 13.sp,
                            color: isRead ? Colors.grey[600] : Colors.black87,
                            fontWeight: isRead ? FontWeight.normal : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!isRead && unreadCount > 0) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: CraveColors.dark_red,
                          ),
                          child: Text(
                            '$unreadCount',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(width: 8.w),
                      // Star button
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ctrl.toggleStarThread(conv.id),
                        child: PhosphorIcon(
                          isStarred
                              ? PhosphorIcons.star(PhosphorIconsStyle.fill)
                              : PhosphorIcons.star(PhosphorIconsStyle.light),
                          size: 18.sp,
                          color: isStarred ? const Color(0xFFFFB800) : Colors.grey[400],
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

  // --- SORT BY BOTTOM SHEET ---
  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Sort & Filter Chats",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              ...ChatSortFilter.values.map((filter) {
                final isSelected = ctrl.selectedSortFilter.value == filter;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: PhosphorIcon(
                    _iconForFilter(filter)(PhosphorIconsStyle.regular),
                    color: isSelected ? CraveColors.dark_red : Colors.grey[700],
                    size: 22.sp,
                  ),
                  title: Text(
                    filter.label,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? CraveColors.dark_red : Colors.black87,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check, color: CraveColors.dark_red)
                      : null,
                  onTap: () {
                    ctrl.setSortFilter(filter);
                    Navigator.pop(context);
                  },
                );
              }),
              SizedBox(height: 10.h),
            ],
          ),
        );
      },
    );
  }

  PhosphorIconData Function(PhosphorIconsStyle) _iconForFilter(ChatSortFilter filter) {
    switch (filter) {
      case ChatSortFilter.recent:
        return PhosphorIcons.clock;
      case ChatSortFilter.unread:
        return PhosphorIcons.envelopeSimple;
      case ChatSortFilter.closeby:
        return PhosphorIcons.mapPin;
      case ChatSortFilter.online:
        return PhosphorIcons.checkCircle;
      case ChatSortFilter.chatRequests:
        return PhosphorIcons.chatsCircle;
    }
  }
}
