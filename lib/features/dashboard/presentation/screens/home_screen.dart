import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/adjust_preference_screen.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/flash_cravings_feed_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/empty_error_state.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/send_crave_note_dialog.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/voice_bio_player_widget.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../notifications/presentation/controller/notifications_controller.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/change_location_sheet.dart';
import 'package:icrave_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:icrave_mobile/utils/services/user_location_service.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  bool _manualSwipeInProgress = false;
  String? _manualProfileId;

  DashboardController dashCtrl = Get.find<DashboardController>();
  final CardSwiperController _swiperController = CardSwiperController();
  final NotificationsController notificationsController =
      Get.find<NotificationsController>();
  AuthController authCtrl = Get.find<AuthController>();
  late AnimationController _animationController;
  late Animation<double> _optionsScaleAnimation;

  int _currentMatchIndex = 0;
  final Map<String, int> _photoIndices = {};

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _optionsScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    // Start animation when widget is built
    _animationController.forward();
    dashCtrl.loadMatches();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserLocationService().autoCheckAndUpdateLocation();
    });
  }

  String _getUserGenericAddress() {
    if (Get.isRegistered<UserData>()) {
      final user = Get.find<UserData>();
      final generic = LocationUtils.toGenericAddress(user.address);
      if (generic.isNotEmpty) return generic;
    }
    return 'Nearby';
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (dashCtrl.isLoadingMatches.value) {
            return Stack(
              children: [
                _buildAppHeader(),
                Align(
                  alignment: Alignment.center,
                  child: HeartBeatAnimation(),
                ),
              ],
            );
          }

          if (!dashCtrl.isValidresponse.value) {
            return RefreshIndicator.adaptive(
               color: CraveColors.dark_red,
              onRefresh: () async {
                await dashCtrl.loadMatches();
              },
              child: Stack(
                children: [
                  _buildAppHeader(),
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height - 100,
                        child: Center(
                          child: ICraveErrorState(message: "An Error Occurred"),
                        ),
                      ),
                    ],
                  ),
                  // const Align(
                  //   alignment: Alignment.center,
                  //   child: ICraveErrorState(message: "An Error Occurred"),
                  // ),
                ],
              ),
            );
          }

          if (dashCtrl.potentialMatches.isEmpty) {
            return RefreshIndicator.adaptive(
              color: CraveColors.dark_red,
              onRefresh: () async {
                await dashCtrl.loadMatches();
              },
              child: Stack(
                children: [
                  _buildAppHeader(),
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height - 120.h,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 28.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/empty_state_img.png",
                                  height: 180.h,
                                  width: 180.w,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  "No More Cravers Nearby",
                                  style: CraveTextStyles.body2(context).copyWith(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  "You've explored everyone matching your current preferences. Adjust filters to discover more people!",
                                  style: CraveTextStyles.caption1(context).copyWith(
                                    fontSize: 13.sp,
                                    color: Colors.grey[600],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 20.h),
                                CraveButton(
                                  onPressed: () {
                                    Get.to(() => const AdjustPreferenceScreen());
                                  },
                                  text: "Adjust Discovery Preferences",
                                ),
                                SizedBox(height: 10.h),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Get.to(() => const FlashCravingsFeedScreen());
                                  },
                                  icon: Text("🔥", style: TextStyle(fontSize: 14.sp)),
                                  label: Text(
                                    "Explore Flash Cravings",
                                    style: TextStyle(
                                      color: const Color(0xFFFF2A54),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFFFF2A54), width: 1.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24.r),
                                    ),
                                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                                  ),
                                ),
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

          return RefreshIndicator.adaptive(
            color: CraveColors.dark_red,
            onRefresh: () async {
              await dashCtrl.loadMatches();
            },
            child: Stack(
              children: [
                CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      child: _buildCardStack(),
                    ),
                  ],
                ),
                _buildAppHeader(),
                Positioned(
                  bottom: 12.h,
                  left: 0,
                  right: 0,
                  child: _buildActionDock(),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCardStack() {
    return Obx(() {
      final matches = dashCtrl.potentialMatches;
      return CardSwiper(
        controller: _swiperController,
        padding: EdgeInsets.zero,
        numberOfCardsDisplayed: matches.length > 2 ? 3 : (matches.isEmpty ? 1 : matches.length),
        cardsCount: matches.length,
        cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
          return _buildProfileCard(
              matches[index], percentThresholdX);
        },
        onSwipe: _handleSwipe,
        onUndo: _handleUndoCallback,
        onEnd: dashCtrl.loadMoreMatches,
      );
    });
  }

  Widget _buildAppHeader() {
    return Positioned(
      top: 26.h,
      left: 14.w,
      right: 14.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Line 1: Logo
          Image.asset(
            "${CraveConstants.baseImg}/app_logo_red.png",
            width: 72.w,
            height: 32.h,
            semanticLabel: 'App Logo',
          ),
          SizedBox(height: 8.h),
          // Line 2: Others under it towards the right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  ChangeLocationSheet.show(context);
                  if (mounted) setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: Colors.grey.shade300, width: 0.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                        size: 12.sp,
                        color: CraveColors.dark_red,
                      ),
                      SizedBox(width: 4.w),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 100.w),
                        child: Text(
                          _getUserGenericAddress(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Get.to(() => const FlashCravingsFeedScreen());
                    },
                    child: Container(
                      height: 34.h,
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2A101C), Color(0xFF190B14)],
                        ),
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: const Color(0xFFFF2A54), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF2A54).withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("🔥", style: TextStyle(fontSize: 12.sp)),
                          SizedBox(width: 3.w),
                          Text(
                            "Flash",
                            style: TextStyle(
                              color: const Color(0xFFFF2A54),
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  _buildIconButton(
                    PhosphorIcon(
                      PhosphorIcons.sliders(
                        PhosphorIconsStyle.light,
                      ),
                      color: CraveColors.dark_red,
                      size: 18.sp,
                    ),
                    () {
                      Get.to(() => const AdjustPreferenceScreen());
                    },
                  ),
                  SizedBox(width: 6.w),
                  Obx(() {
                    final count = notificationsController.notificationCount.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _buildIconButton(
                          PhosphorIcon(
                            PhosphorIcons.bellSimple(PhosphorIconsStyle.light),
                            color: CraveColors.dark_red,
                            size: 18.sp,
                          ),
                          () {
                            notificationsController.fetchNotifications();
                            Get.to(() => const NotificationScreen());
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            top: 2.h,
                            right: 2.w,
                            child: Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF2A54),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openProfile(PotentialMatch profile) {
    NavigationService().pushWithAnimUp(
      page: ProfileInfoScreen(potentialMatch: profile),
    );
  }

  void _handleUndo() {
    HapticFeedback.lightImpact();
    _swiperController.undo();
  }

  void _handleProfileInfo() {
    final matches = dashCtrl.potentialMatches;
    if (matches.isEmpty) return;
    final index = _currentMatchIndex.clamp(0, matches.length - 1);
    _openProfile(matches[index]);
  }

  bool _handleUndoCallback(
    int? previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    final matches = dashCtrl.potentialMatches;
    if (matches.isNotEmpty) {
      _currentMatchIndex = (currentIndex ?? 0).clamp(0, matches.length - 1);
    }
    return true;
  }

  Future<bool> _handleSwipe(
    int? previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    if (!mounted) {
      return true;
    }

    final matches = dashCtrl.potentialMatches;
    if (matches.isEmpty) {
      return true;
    }

    final swipedIndex = (previousIndex ?? 0).clamp(0, matches.length - 1);
    final profile = matches[swipedIndex];
    final action = _getActionFromDirection(direction);

    _currentMatchIndex = (currentIndex ?? (swipedIndex + 1)).clamp(0, matches.length - 1);

    if (_manualSwipeInProgress && _manualProfileId == profile.profile.id) {
      _manualSwipeInProgress = false;
      _manualProfileId = null;
      return true;
    }

    if (action.isEmpty) {
      return true;
    }

    unawaited(_processSwipeAction(profile, action, direction));

    HapticFeedback.selectionClick();

    return true;
  }

  Future<void> _processSwipeAction(
      PotentialMatch profile, String action, CardSwiperDirection direction) async {
    try {
      final matchResponse =
          await dashCtrl.interactMatch(profile.profile.id, action);

      if (!mounted) {
        return;
      }

      if (matchResponse?.isMatch == true &&
          (direction == CardSwiperDirection.right ||
              direction == CardSwiperDirection.top)) {
        NavigationService()
            .push(page: MatchedScreen.path, arguments: {"profile": profile});
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      showError('Failed to process swipe: ${e.toString()}');
    }
  }

  CardSwiperDirection? _getDirectionFromAction(String action) {
    switch (action) {
      case 'like':
        return CardSwiperDirection.right;
      case 'dislike':
        return CardSwiperDirection.left;
      case 'superlike':
        return CardSwiperDirection.top;
      default:
        return null;
    }
  }

  String _getActionFromDirection(
    CardSwiperDirection direction,
  ) {
    return switch (direction) {
      CardSwiperDirection.right => 'like',
      CardSwiperDirection.left => 'dislike',
      CardSwiperDirection.top => 'superlike',
      _ => '',
    };
  }

  Widget _buildProfileCard(PotentialMatch profile, int swipeOffset) {
    final pictures = profile.profile.pictures;
    final hasPictures = pictures.isNotEmpty;
    final currentIndex = (_photoIndices[profile.profile.id] ?? 0)
        .clamp(0, hasPictures ? pictures.length - 1 : 0);
    final rawUrl = hasPictures ? pictures[currentIndex].url : null;
    final imageUrl = _sanitizeUrl(rawUrl);

    return RepaintBoundary(
      child: Container(
        height: double.infinity,
        decoration: const BoxDecoration(),
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: hasPictures && imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: Colors.black12,
                      ),
                      errorWidget: (_, __, ___) => _fallbackCardImage(),
                    )
                  : _fallbackCardImage(),
            ),

            // Top story progress indicators for multi-photo profiles
            if (hasPictures && pictures.length > 1)
              Positioned(
                top: 104.h,
                left: 14.w,
                right: 14.w,
                child: Row(
                  children: List.generate(pictures.length, (i) {
                    final isCurrent = i == currentIndex;
                    return Expanded(
                      child: Container(
                        height: 3.5.h,
                        margin: EdgeInsets.symmetric(horizontal: 2.w),
                        decoration: BoxDecoration(
                          color: isCurrent ? Colors.white : Colors.white.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(4.r),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

            // Tap zones to cycle photos
            if (hasPictures && pictures.length > 1)
              Positioned(
                top: 100.h,
                bottom: 220.h,
                left: 0,
                right: 0,
                child: Row(
                  children: [
                    // Tap left 40%: previous photo
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          if (currentIndex > 0) {
                            setState(() {
                              _photoIndices[profile.profile.id] = currentIndex - 1;
                            });
                            HapticFeedback.selectionClick();
                          }
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),
                    // Tap right 60%: next photo
                    Expanded(
                      flex: 6,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          if (currentIndex < pictures.length - 1) {
                            setState(() {
                              _photoIndices[profile.profile.id] = currentIndex + 1;
                            });
                            HapticFeedback.selectionClick();
                          }
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),

            // Multi-layer gradient overlay (bottom dark fade)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.92),
                        Colors.black.withOpacity(0.55),
                        Colors.transparent,
                        Colors.black.withOpacity(0.25),
                      ],
                      stops: const [0.0, 0.32, 0.62, 1.0],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
            ),

            // Profile Info Overlay (positioned above the bottom action dock)
            Positioned(
              bottom: 84.h,
              left: 16.w,
              right: 16.w,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openProfile(profile),
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < -100) {
                    _openProfile(profile);
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Voice Bio pill player (if available)
                    if (profile.profile.voiceBioUrl != null &&
                        profile.profile.voiceBioUrl!.isNotEmpty) ...[
                      VoiceBioPlayerWidget(
                        audioUrl: profile.profile.voiceBioUrl!,
                        durationSeconds: profile.profile.voiceBioDuration,
                        isCompact: true,
                      ),
                      SizedBox(height: 8.h),
                    ],

                    // Badges row: Compatibility + Crave Note
                    Row(
                      children: [
                        if (profile.matchScore > 0 || profile.interestOverlap > 0) ...[
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2A101C), Color(0xFF190B14)],
                              ),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: const Color(0xFFFF2A54),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF2A54).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("⚡", style: TextStyle(fontSize: 11.sp)),
                                SizedBox(width: 4.w),
                                Text(
                                  profile.matchScore > 0
                                      ? "${(profile.matchScore * 100).toInt()}% Match"
                                      : "${profile.interestOverlap} Shared Interests",
                                  style: TextStyle(
                                    color: const Color(0xFFFF2A54),
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                        ],
                        GestureDetector(
                          onTap: _openCraveNoteDialog,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  PhosphorIcons.chatTeardropText(PhosphorIconsStyle.fill),
                                  color: const Color(0xFFFF2A54),
                                  size: 13.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  "Add Note",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Name, Age, Verified badge & active dot
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            "${profile.profile.firstName}, ${profile.profile.age}",
                            style: CraveTextStyles.body1(context).copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 22.sp,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (profile.profile.isVerified) ...[
                          SizedBox(width: 6.w),
                          Icon(
                            Icons.verified,
                            color: const Color(0xFF00B2FF),
                            size: 20.sp,
                          ),
                        ],
                        SizedBox(width: 8.w),
                        Container(
                          width: 8.w,
                          height: 8.h,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Distance & Address
                    Row(
                      children: [
                        Expanded(
                          child: BioContainer(
                            text: "${profile.distance} km away",
                            asset: "${CraveConstants.baseSvg}/map.svg",
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: BioContainer(
                            text: LocationUtils.toGenericAddress(profile.profile.address).isNotEmpty
                                ? LocationUtils.toGenericAddress(profile.profile.address)
                                : "Nearby",
                            asset: "${CraveConstants.baseSvg}/house.svg",
                          ),
                        ),
                      ],
                    ),

                    // Bio Snippet
                    if (profile.profile.bio != null && profile.profile.bio!.trim().isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        profile.profile.bio!,
                        style: CraveTextStyles.caption1(context).copyWith(
                          color: Colors.white70,
                          fontSize: 11.5.sp,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    SizedBox(height: 8.h),
                    // Tap for details indicator
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIcons.caretUp(PhosphorIconsStyle.bold),
                            color: Colors.white60,
                            size: 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "Tap for full profile & bio",
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Swipe stamps (LIKE / DISLIKE)
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      AnimatedOpacity(
                        opacity: swipeOffset > 0 ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Image.asset(
                          "${CraveConstants.baseImg}/like.png",
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: swipeOffset < 0 ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Image.asset(
                          "${CraveConstants.baseImg}/dislike.png",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _sanitizeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  Widget _fallbackCardImage() {
    return Container(
      color: Colors.black12,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: 64.sp,
        color: Colors.white54,
      ),
    );
  }

  Widget _buildActionDock() {
    return ScaleTransition(
      scale: _optionsScaleAnimation,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Rewind (Undo)
            _buildDockButton(
              size: 44.r,
              icon: PhosphorIcon(
                PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold),
                color: const Color(0xFFF59E0B),
                size: 20.sp,
              ),
              backgroundColor: const Color(0xFF1E1E24).withOpacity(0.92),
              borderColor: const Color(0xFFF59E0B).withOpacity(0.35),
              onTap: _handleUndo,
            ),
            // 2. Pass (Dislike)
            _buildDockButton(
              size: 54.r,
              icon: PhosphorIcon(
                PhosphorIcons.x(PhosphorIconsStyle.bold),
                color: const Color(0xFFFF3B30),
                size: 26.sp,
              ),
              backgroundColor: const Color(0xFF1E1E24).withOpacity(0.92),
              borderColor: const Color(0xFFFF3B30).withOpacity(0.4),
              onTap: () => _handleManualAction('dislike'),
            ),
            // 3. Super Crave
            _buildDockButton(
              size: 46.r,
              icon: PhosphorIcon(
                PhosphorIcons.fire(PhosphorIconsStyle.fill),
                color: const Color(0xFFFF8A00),
                size: 22.sp,
              ),
              backgroundColor: const Color(0xFF1E1E24).withOpacity(0.92),
              borderColor: const Color(0xFFFF8A00).withOpacity(0.4),
              onTap: () => _handleManualAction('superlike'),
            ),
            // 4. Crave (Hero Action)
            _buildDockButton(
              size: 60.r,
              icon: PhosphorIcon(
                PhosphorIcons.heart(PhosphorIconsStyle.fill),
                color: Colors.white,
                size: 28.sp,
              ),
              gradient: const LinearGradient(
                colors: [CraveColors.dark_red, Color(0xFFFF2A54)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: CraveColors.dark_red.withOpacity(0.55),
                  blurRadius: 16,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
              onTap: () => _handleManualAction('like'),
              onLongPress: _openCraveNoteDialog,
            ),
            // 5. Profile Info
            _buildDockButton(
              size: 44.r,
              icon: PhosphorIcon(
                PhosphorIcons.info(PhosphorIconsStyle.bold),
                color: Colors.white,
                size: 20.sp,
              ),
              backgroundColor: const Color(0xFF1E1E24).withOpacity(0.92),
              borderColor: Colors.white.withOpacity(0.25),
              onTap: _handleProfileInfo,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDockButton({
    required double size,
    required Widget icon,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    Color? backgroundColor,
    Color? borderColor,
    Gradient? gradient,
    List<BoxShadow>? boxShadow,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: onLongPress != null
          ? () {
              HapticFeedback.heavyImpact();
              onLongPress();
            }
          : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient == null ? (backgroundColor ?? Colors.black54) : null,
          gradient: gradient,
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.5)
              : null,
          boxShadow: boxShadow ?? [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(child: icon),
      ),
    );
  }

  Widget _buildIconButton(PhosphorIcon icon, VoidCallback onPressed) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        width: 36.w,
        height: 36.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.94),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade200, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: icon,
      ),
    );
  }

  void _openCraveNoteDialog() {
    final matches = dashCtrl.potentialMatches;
    if (matches.isEmpty) return;
    final index = _currentMatchIndex.clamp(0, matches.length - 1);
    final profile = matches[index];
    final primaryPic = profile.profile.pictures.isNotEmpty
        ? profile.profile.pictures.first.url
        : null;

    SendCraveNoteDialog.show(
      context: context,
      userName: profile.profile.firstName,
      userPhoto: primaryPic,
      onSendWithNote: (note) {
        _handleManualActionWithComment('like', note);
      },
      onJustLike: () {
        _handleManualAction('like');
      },
    );
  }

  Future<void> _handleManualActionWithComment(String action, String comment) async {
    try {
      final matches = dashCtrl.potentialMatches;
      if (matches.isEmpty) {
        showError('No more matches.');
        return;
      }

      final index = _currentMatchIndex.clamp(0, matches.length - 1);
      final profile = matches[index];
      final direction = _getDirectionFromAction(action);
      if (direction == null) {
        return;
      }

      _manualSwipeInProgress = true;
      _manualProfileId = profile.profile.id;

      unawaited(() async {
        try {
          final matchResponse = await dashCtrl.interactMatch(
            profile.profile.id,
            action,
            comment: comment,
          );
          if (mounted && matchResponse?.isMatch == true) {
            NavigationService().push(
              page: MatchedScreen.path,
              arguments: {"profile": profile},
            );
          }
        } catch (e) {
          if (mounted) showError('Failed to send note: ${e.toString()}');
        }
      }());

      _swiperController.swipe(direction);
      HapticFeedback.selectionClick();
    } catch (e) {
      showError('Failed to process action: ${e.toString()}');
    }
  }

  Future<void> _handleManualAction(String action) async {
    try {
      final matches = dashCtrl.potentialMatches;
      if (matches.isEmpty) {
        showError('No more matches.');
        return;
      }

      final index = _currentMatchIndex.clamp(0, matches.length - 1);
      final profile = matches[index];
      final direction = _getDirectionFromAction(action);
      if (direction == null) {
        return;
      }

      _manualSwipeInProgress = true;
      _manualProfileId = profile.profile.id;
      unawaited(_processSwipeAction(profile, action, direction));

      _swiperController.swipe(direction);
      HapticFeedback.selectionClick();
    } catch (e) {
      showError('Failed to process action: ${e.toString()}');
    }
  }
}
