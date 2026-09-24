import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/profile_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/non_lib_carousel.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/voice_bio_player_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ProfileInfoScreen extends StatefulWidget {
  static const String path = "/profileinfoscreen";

  final PotentialMatch potentialMatch;
  final bool showActionDock;
  final bool isSelf;

  ProfileInfoScreen({
    super.key,
    required this.potentialMatch,
    this.showActionDock = true,
    this.isSelf = false,
  });

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  ProfileController profileCtrl = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    String name = widget.potentialMatch.profile.firstName;

    final currentUserId = Get.isRegistered<UserData>() ? Get.find<UserData>().id : '';
    final isViewingSelf = widget.isSelf ||
        (currentUserId.isNotEmpty &&
            (widget.potentialMatch.profile.id == currentUserId ||
                widget.potentialMatch.matchUserId == currentUserId));
    final shouldShowDock = widget.showActionDock && !isViewingSelf;

    return Scaffold(
      appBar: CraveAppBar(
        hasBackButton: true,
        title: isViewingSelf ? "Profile Preview" : "Meet $name",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Carousel Section
            ProfileCarouselSlider(
              carouselHeight: 400.h,
              imageUrls: widget.potentialMatch.profile.pictures,
            ),
            SizedBox(height: 6.h),

            if (shouldShowDock) ...[
              options(),
              SizedBox(height: 18.h),
            ] else
              SizedBox(height: 12.h),
            RichText(
              text: TextSpan(
                text: "${name}, ",
                style: CraveTextStyles.body1(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(
                    text: "${widget.potentialMatch.profile.age}",
                    style: CraveTextStyles.body1(context).copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            if (widget.potentialMatch.profile.bio != null &&
                widget.potentialMatch.profile.bio!.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                widget.potentialMatch.profile.bio!,
                style: CraveTextStyles.caption1(context)
                    .copyWith(fontWeight: FontWeight.w400, color: Colors.grey.shade800),
              ),
            ],

            if (widget.potentialMatch.profile.voiceBioUrl != null &&
                widget.potentialMatch.profile.voiceBioUrl!.isNotEmpty) ...[
              SizedBox(height: 14.h),
              VoiceBioPlayerWidget(
                audioUrl: widget.potentialMatch.profile.voiceBioUrl!,
                durationSeconds: widget.potentialMatch.profile.voiceBioDuration,
                isLightMode: true,
              ),
            ],

            SizedBox(height: 18.h),
            // Chips Row
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                BioContainer(
                  text: "${widget.potentialMatch.distance} km away",
                  asset: "${CraveConstants.baseSvg}/map.svg",
                  color: CraveColors.dark_red,
                  textColor: CraveColors.dark_red,
                  opacity: 0.05,
                ),
                SizedBox(
                  width: 8.w,
                ),
                BioContainer(
                  text: widget.potentialMatch.profile.address,
                  asset: "${CraveConstants.baseSvg}/house.svg",
                  color: CraveColors.dark_red,
                  textColor: CraveColors.dark_red,
                  opacity: 0.05,
                ),
              ],
            ),

            SizedBox(height: 40.h),

            if (isViewingSelf)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h),
                child: Center(
                  child: Text(
                    "This is a preview of how your profile appears to others.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                      child: Column(
                    children: [
                      if (widget.showActionDock) ...[
                        CraveButton.withIcon(
                          onPressed: () async {
                            String targetAgoraUsername = widget.potentialMatch.profile.agoraUsername;
                            final targetUserId = widget.potentialMatch.profile.id.isNotEmpty
                                ? widget.potentialMatch.profile.id
                                : widget.potentialMatch.matchUserId;

                            if (targetAgoraUsername.isEmpty && targetUserId.isNotEmpty) {
                              showLoading();
                              try {
                                if (Get.isRegistered<MatchesService>()) {
                                  final matchesService = Get.find<MatchesService>();
                                  final profileRes = await matchesService.getUserProfile(targetUserId);
                                  if (profileRes.isSuccess && profileRes.data != null) {
                                    targetAgoraUsername = profileRes.data['agoraUsername']?.toString() ?? '';
                                  }
                                }
                              } catch (e) {
                                // ignore
                              } finally {
                                hideLoading();
                              }
                            }

                            final updatedMatch = PotentialMatch(
                              id: widget.potentialMatch.id,
                              matchUserId: targetUserId,
                              interestOverlap: widget.potentialMatch.interestOverlap,
                              matchScore: widget.potentialMatch.matchScore,
                              questionCompatibility: widget.potentialMatch.questionCompatibility,
                              distance: widget.potentialMatch.distance,
                              profile: Profile(
                                id: targetUserId,
                                firstName: widget.potentialMatch.profile.firstName,
                                bio: widget.potentialMatch.profile.bio,
                                age: widget.potentialMatch.profile.age,
                                address: widget.potentialMatch.profile.address,
                                pictures: widget.potentialMatch.profile.pictures,
                                agoraUsername: targetAgoraUsername,
                                isVerified: widget.potentialMatch.profile.isVerified,
                              ),
                            );

                            NavigationService().push(
                              page: ConversationScreen.path,
                              arguments: {'userData': updatedMatch},
                            );
                          },
                          text: "Message ${name}",
                          asset: "${CraveConstants.baseSvg}/chat.svg",
                        ),
                        SizedBox(height: 12.h),
                      ],
                    CraveButton.withIcon(
                      onPressed: () {

                      },
                      text: "Share ${name} Profile",
                      asset: "${CraveConstants.baseSvg}/sharefat.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        profileCtrl.blockUser(widget.potentialMatch);

                      },
                      text: "Block ${name}",
                      asset: "${CraveConstants.baseSvg}/prohibiticon.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        _showReportDialog(context);
                      },
                      text: "Report ${name}",
                      asset: "${CraveConstants.baseSvg}/flag.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        profileCtrl.unmatchUser(widget.potentialMatch);
                      },
                      text: "Unmatch ${name}",
                      asset: "${CraveConstants.baseSvg}/x.svg",
                    ),
                    SizedBox(height: 12.h),
                  ],
                )),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Report ${widget.potentialMatch.profile.firstName}"),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(
            hintText: "Enter reason for reporting...",
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              profileCtrl.reportUser(widget.potentialMatch, reasonCtrl.text);
            },
            child: const Text("Report", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget options() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.x(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          opacity: 0.05,
          color: CraveColors.dark_red,
          onTap: () {
            profileCtrl.handleManualAction(widget.potentialMatch,"dislike");
          },
          onClickIcon: Icon(
            PhosphorIcons.x(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(
          width: 9.w,
        ),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          opacity: 0.05,
          color: CraveColors.dark_red,
          onTap: () {
            profileCtrl.handleManualAction(widget.potentialMatch,"superlike");
          },
          onClickIcon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(
          width: 9.w,
        ),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.heart(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          opacity: 0.05,
          color: CraveColors.dark_red,
          onTap: () {
            profileCtrl.handleManualAction(widget.potentialMatch,"like");
          },
          onClickIcon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
      ],
    );
  }
}
