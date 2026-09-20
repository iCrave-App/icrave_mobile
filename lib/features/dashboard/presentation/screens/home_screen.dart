import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/flash_cravings_feed_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/empty_error_state.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/empty_potential_matches.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/view_profile.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../notifications/presentation/controller/notifications_controller.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';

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

          if (dashCtrl.potentialMatches!.isEmpty) {
            return RefreshIndicator.adaptive(
              color: CraveColors.dark_red,
              onRefresh: () async {
                await dashCtrl.loadMatches();
              },
              child: Stack(
                children: [
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height - 100,
                        child: Center(
                          child: ICraveEmptyState(
                            height: 240.h,
                            width: 240.w,
                            message: "No matches Found",
                            showButton: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildAppHeader(),
                  // Align(
                  //   alignment: Alignment.center,
                  //   child: ICraveEmptyState(
                  //     height: 240.h,
                  //     width: 240.w,
                  //     message: "No matches Found",
                  //     showButton: true,
                  //   ),
                  // ),
                ],
              ),
            );
          }

          return RefreshIndicator.adaptive(
             color: CraveColors.dark_red,
            onRefresh: () async {
              await dashCtrl.loadMatches();
            },
            //  GestureDetector(
            //     onPanUpdate: (details) {
            //       // Detect downward swipe at the top of screen for refresh
            //       if (details.globalPosition.dy < 100 && details.delta.dy > 8) {
            //         if (!dashCtrl.isLoadingMatches.value) {
            //           dashCtrl.loadMatches();
            //           HapticFeedback.lightImpact();
            //         }
            //       }
            //     },
            child: Stack(
              children: [
                // _buildCardStack(),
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
                  bottom: MediaQuery.of(context).size.height * 0.2,
                  right: 14,
                  child: _buildActionOptions(),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCardStack() {
    return Obx(() => CardSwiper(
          controller: _swiperController,
          padding: EdgeInsets.zero,
          numberOfCardsDisplayed: dashCtrl.potentialMatches!.length,
          cardsCount: dashCtrl.potentialMatches!.length,
          cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
            return _buildProfileCard(
                dashCtrl.potentialMatches![index], percentThresholdX);
          },
          onSwipe: _handleSwipe,
          onEnd: dashCtrl.loadMoreMatches,
        ));
  }

  Widget _buildAppHeader() {
    return Positioned(
      top: 0,
      left: 16,
      right: 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              "${CraveConstants.baseImg}/app_logo_red.png",
              width: 72.w,
              height: 38.h,
              semanticLabel: 'App Logo',
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Get.to(() => const FlashCravingsFeedScreen());
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2A101C), Color(0xFF190B14)],
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: const Color(0xFFFF2A54), width: 1.2),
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
                        Text("🔥", style: TextStyle(fontSize: 13.sp)),
                        SizedBox(width: 4.w),
                        Text(
                          "Flash Cravings",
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
                ),
                SizedBox(width: 8.w),
                _buildIconButton(
                    PhosphorIcon(
                      PhosphorIcons.sliders(
                        PhosphorIconsStyle.light,
                      ),
                      color: CraveColors.dark_red,
                    ),
                    () { Get.to(const AppSettingScreen()); }),
                const SizedBox(width: 4),
                _buildIconButton(
                    PhosphorIcon(
                      PhosphorIcons.bellSimple(PhosphorIconsStyle.light),
                      color: CraveColors.dark_red,
                    ), () {
                  notificationsController.fetchNotifications();
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionOptions() {
    return ScaleTransition(
      scale: _optionsScaleAnimation,
      child: options(),
    );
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
    if (matches == null || matches.isEmpty) {
      return true;
    }

    final swipedIndex = (previousIndex ?? 0).clamp(0, matches.length - 1);
    final profile = matches[swipedIndex];
    final action = _getActionFromDirection(direction);

    _currentMatchIndex = currentIndex ?? swipedIndex;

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
    final hasPictures = profile.profile.pictures.isNotEmpty;
    final rawUrl = hasPictures ? profile.profile.pictures.first.url : null;
    final imageUrl = _sanitizeUrl(rawUrl);

    return RepaintBoundary(
      child: Container(
        height: double.infinity,
        decoration: BoxDecoration(),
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
            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black,
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            // Profile Info
            Positioned(
              bottom: 0,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      text: "${profile.profile.firstName}, ",
                      style: CraveTextStyles.body1(context).copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: Colors.white),
                      children: [
                        TextSpan(
                          text: profile.profile.age.toString(),
                          style: CraveTextStyles.body1(context).copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: BioContainer(
                          text: "${profile.distance.toString()} km away",
                          asset: "${CraveConstants.baseSvg}/map.svg",
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: BioContainer(
                          text: profile.profile.address,
                          asset: "${CraveConstants.baseSvg}/house.svg",
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    profile.profile.bio ?? "No bio provided yet.",
                    style: CraveTextStyles.caption1(context)
                        .copyWith(color: Colors.white70, fontSize: 11.sp, fontStyle: FontStyle.italic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.h),
                  Center(child: ViewProfile(profile))
                ],
              ),
            ),

            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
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

  Widget options() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.x(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          onTap: () {
            _handleManualAction('dislike');
          },
          onClickIcon: Icon(
            PhosphorIcons.x(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          onTap: () {
            _handleManualAction('superlike');
          },
          onClickIcon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.heart(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          onTap: () {
            _handleManualAction('like');
          },
          onClickIcon: Icon(
            PhosphorIcons.heart(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
      ],
    );
  }

  _buildIconButton(PhosphorIcon icon, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: icon,
      splashColor: CraveColors.dark_red,
    );
  }

  Future<void> _handleManualAction(String action) async {
    try {
      final matches = dashCtrl.potentialMatches;
      if (matches == null || matches.isEmpty) {
        showError('No more matches.');
        return;
      }

      final profile = matches[_currentMatchIndex];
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
