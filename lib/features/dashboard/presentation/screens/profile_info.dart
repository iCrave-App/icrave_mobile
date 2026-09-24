import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart' hide Picture;
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/profile_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/non_lib_carousel.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/voice_bio_player_widget.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ProfileInfoScreen extends StatefulWidget {
  static const String path = "/profileinfoscreen";

  final PotentialMatch potentialMatch;
  final bool showActionDock;
  final bool isSelf;

  const ProfileInfoScreen({
    super.key,
    required this.potentialMatch,
    this.showActionDock = true,
    this.isSelf = false,
  });

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  final ProfileController profileCtrl = Get.put(ProfileController());
  late PotentialMatch _currentMatch;

  @override
  void initState() {
    super.initState();
    _currentMatch = widget.potentialMatch;
    _loadFullProfileDetails();
  }

  Future<void> _loadFullProfileDetails() async {
    final editProfileCtrl = Get.isRegistered<EditProfileController>()
        ? Get.find<EditProfileController>()
        : Get.put(EditProfileController());

    if (editProfileCtrl.editProfileInterestList.value.interests.isEmpty) {
      editProfileCtrl.getEditProfileInterests();
    }
    if (editProfileCtrl.editProfilePhysicalAppearanceList.value.physicalAppearances.isEmpty) {
      editProfileCtrl.getEditProfilePhysicalAppearances(_currentMatch.profile.gender ?? 'both');
    }
    if (editProfileCtrl.editProfileQuestionsList.isEmpty) {
      editProfileCtrl.getEditProfileOnboardingQuestions();
    }

    final targetUserId = _currentMatch.profile.id.isNotEmpty
        ? _currentMatch.profile.id
        : _currentMatch.matchUserId;

    if (targetUserId.isEmpty) return;

    try {
      if (Get.isRegistered<MatchesService>()) {
        final matchesService = Get.find<MatchesService>();
        final res = await matchesService.getUserProfile(targetUserId);
        if (res.isSuccess && res.data != null && mounted) {
          final data = res.data;
          setState(() {
            final p = _currentMatch.profile;
            _currentMatch = _currentMatch.copyWith(
              profile: p.copyWith(
                bio: (data['bio']?.toString().isNotEmpty == true)
                    ? data['bio'].toString()
                    : p.bio,
                address: (data['address']?.toString().isNotEmpty == true)
                    ? data['address'].toString()
                    : p.address,
                agoraUsername: (data['agoraUsername']?.toString().isNotEmpty == true)
                    ? data['agoraUsername'].toString()
                    : p.agoraUsername,
                voiceBioUrl: (data['voiceBioUrl']?.toString().isNotEmpty == true)
                    ? data['voiceBioUrl'].toString()
                    : p.voiceBioUrl,
                voiceBioDuration: (data['voiceBioDuration'] as num?)?.toInt() ?? p.voiceBioDuration,
                isVerified: (data['isVerified'] as bool?) ?? p.isVerified,
                gender: data['gender']?.toString() ?? p.gender,
                objective: data['objective']?.toString() ?? p.objective,
                interests: data['interests'] is List ? (data['interests'] as List) : p.interests,
                physicalAppearance: data['physicalAppearance'] is List
                    ? (data['physicalAppearance'] as List)
                    : p.physicalAppearance,
                onboardingResponses: data['onboardingResponses'] is List
                    ? (data['onboardingResponses'] as List)
                    : p.onboardingResponses,
                pictures: (data['pictures'] is List && (data['pictures'] as List).isNotEmpty)
                    ? (data['pictures'] as List).map((item) => Picture.fromJson(item)).toList()
                    : p.pictures,
              ),
            );
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading full user profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _currentMatch.profile;
    final name = profile.firstName;

    final currentUserId = Get.isRegistered<UserData>() ? Get.find<UserData>().id : '';
    final isViewingSelf = widget.isSelf ||
        (currentUserId.isNotEmpty &&
            (profile.id == currentUserId ||
                _currentMatch.matchUserId == currentUserId));
    final shouldShowDock = widget.showActionDock && !isViewingSelf;

    final resolvedInterests = _getResolvedInterests(profile.interests);
    final resolvedAppearance = _getResolvedAppearance(profile.physicalAppearance);
    final resolvedPrompts = _getResolvedPrompts(profile.onboardingResponses);

    return Scaffold(
      appBar: CraveAppBar(
        hasBackButton: true,
        title: isViewingSelf ? "Profile Preview" : "Meet $name",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo Gallery Carousel
              ProfileCarouselSlider(
                carouselHeight: 400.h,
                imageUrls: profile.pictures,
              ),
              SizedBox(height: 10.h),

              if (shouldShowDock) ...[
                options(),
                SizedBox(height: 18.h),
              ] else
                SizedBox(height: 10.h),

              // Name, Age and Verified Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: RichText(
                      text: TextSpan(
                        text: "$name, ",
                        style: CraveTextStyles.body1(context).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 22.sp,
                          color: Colors.black87,
                        ),
                        children: [
                          TextSpan(
                            text: "${profile.age}",
                            style: CraveTextStyles.body1(context).copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: 22.sp,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (profile.isVerified) ...[
                    SizedBox(width: 6.w),
                    Icon(
                      PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                      color: const Color(0xFF00B2FE),
                      size: 22.sp,
                    ),
                  ],
                ],
              ),

              // Location, Distance, and Gender Badges
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  if (_currentMatch.distance > 0)
                    BioContainer(
                      text: "${_currentMatch.distance} km away",
                      asset: "${CraveConstants.baseSvg}/map.svg",
                      color: CraveColors.dark_red,
                      textColor: CraveColors.dark_red,
                      opacity: 0.05,
                    ),
                  if (LocationUtils.toGenericAddress(profile.address).isNotEmpty)
                    BioContainer(
                      text: LocationUtils.toGenericAddress(profile.address),
                      asset: "${CraveConstants.baseSvg}/house.svg",
                      color: CraveColors.dark_red,
                      textColor: CraveColors.dark_red,
                      opacity: 0.05,
                    ),
                  if (profile.gender != null && profile.gender!.trim().isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                      decoration: BoxDecoration(
                        color: CraveColors.dark_red.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIcons.genderIntersex(PhosphorIconsStyle.light),
                            size: 14.sp,
                            color: CraveColors.dark_red,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            profile.gender!.capitalizeFirst ?? profile.gender!,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: CraveColors.dark_red,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // Dating Intent / Relationship Goals
              if (profile.objective != null && profile.objective!.trim().isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 14.h),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: CraveColors.dark_red.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: CraveColors.dark_red.withOpacity(0.12)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: BoxDecoration(
                          color: CraveColors.dark_red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIcons.heartStraight(PhosphorIconsStyle.fill),
                          color: CraveColors.dark_red,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "DATING INTENT",
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: CraveColors.dark_red,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              profile.objective!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Voice Bio Player
              if (profile.voiceBioUrl != null && profile.voiceBioUrl!.isNotEmpty) ...[
                SizedBox(height: 18.h),
                _buildSectionTitle("Voice Bio", PhosphorIcons.waveform(PhosphorIconsStyle.bold)),
                SizedBox(height: 8.h),
                VoiceBioPlayerWidget(
                  audioUrl: profile.voiceBioUrl!,
                  durationSeconds: profile.voiceBioDuration,
                  isLightMode: true,
                ),
              ],

              // About Me / Bio
              if (profile.bio != null && profile.bio!.trim().isNotEmpty) ...[
                SizedBox(height: 18.h),
                _buildSectionTitle("About Me", PhosphorIcons.user(PhosphorIconsStyle.bold)),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    profile.bio!,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey.shade800,
                      height: 1.45,
                    ),
                  ),
                ),
              ],

              // Passions & Interests
              if (resolvedInterests.isNotEmpty) ...[
                SizedBox(height: 20.h),
                _buildSectionTitle("Passions & Interests", PhosphorIcons.sparkle(PhosphorIconsStyle.bold)),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: resolvedInterests.map((interest) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: CraveColors.dark_red.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: CraveColors.dark_red.withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIcons.tag(PhosphorIconsStyle.light),
                            size: 13.sp,
                            color: CraveColors.dark_red,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            interest,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: CraveColors.dark_red,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Physical Appearance
              if (resolvedAppearance.isNotEmpty) ...[
                SizedBox(height: 20.h),
                _buildSectionTitle("Physical Appearance", PhosphorIcons.personSimple(PhosphorIconsStyle.bold)),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: resolvedAppearance.map((trait) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIcons.checkCircle(PhosphorIconsStyle.light),
                            size: 13.sp,
                            color: Colors.grey.shade700,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            trait,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Lifestyle Prompts & Q&A Responses
              if (resolvedPrompts.isNotEmpty) ...[
                SizedBox(height: 22.h),
                _buildSectionTitle("Getting to Know $name", PhosphorIcons.chatsCircle(PhosphorIconsStyle.bold)),
                SizedBox(height: 10.h),
                ...resolvedPrompts.map((prompt) {
                  return Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt['question']!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            color: CraveColors.dark_red,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          prompt['answer']!,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade900,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],

              SizedBox(height: 30.h),

              if (isViewingSelf)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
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
                Column(
                  children: [
                    if (widget.showActionDock) ...[
                      CraveButton.withIcon(
                        onPressed: _navigateToChat,
                        text: "Message $name",
                        asset: "${CraveConstants.baseSvg}/chat.svg",
                      ),
                      SizedBox(height: 12.h),
                    ],
                    CraveButton.withIcon(
                      onPressed: () {},
                      text: "Share $name's Profile",
                      asset: "${CraveConstants.baseSvg}/sharefat.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        profileCtrl.blockUser(_currentMatch);
                      },
                      text: "Block $name",
                      asset: "${CraveConstants.baseSvg}/prohibiticon.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        _showReportDialog(context);
                      },
                      text: "Report $name",
                      asset: "${CraveConstants.baseSvg}/flag.svg",
                    ),
                    SizedBox(height: 12.h),
                    CraveTextButton.withIcon(
                      onPressed: () {
                        profileCtrl.unmatchUser(_currentMatch);
                      },
                      text: "Unmatch $name",
                      asset: "${CraveConstants.baseSvg}/x.svg",
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _getResolvedInterests(List<dynamic> items) {
    if (items.isEmpty) return [];
    final editProfileCtrl = Get.isRegistered<EditProfileController>()
        ? Get.find<EditProfileController>()
        : Get.put(EditProfileController());
    final cached = editProfileCtrl.editProfileInterestList.value.interests;

    final result = <String>[];
    for (final item in items) {
      if (item == null) continue;
      if (item is Map) {
        final name = item['name']?.toString() ?? '';
        if (name.isNotEmpty) result.add(name);
      } else {
        final str = item.toString().trim();
        if (RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(str)) {
          final found = cached.firstWhereOrNull((e) => e.id == str);
          if (found != null && found.name != null && found.name!.isNotEmpty) {
            result.add(found.name!);
          }
        } else if (str.isNotEmpty) {
          result.add(str);
        }
      }
    }
    return result;
  }

  List<String> _getResolvedAppearance(List<dynamic> items) {
    if (items.isEmpty) return [];
    final editProfileCtrl = Get.isRegistered<EditProfileController>()
        ? Get.find<EditProfileController>()
        : Get.put(EditProfileController());
    final cached = editProfileCtrl.editProfilePhysicalAppearanceList.value.physicalAppearances;

    final result = <String>[];
    for (final item in items) {
      if (item == null) continue;
      if (item is Map) {
        final name = item['name']?.toString() ?? '';
        if (name.isNotEmpty) result.add(name);
      } else {
        final str = item.toString().trim();
        if (RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(str)) {
          final found = cached.firstWhereOrNull((e) => e.id == str);
          if (found != null && found.name != null && found.name!.isNotEmpty) {
            result.add(found.name!);
          }
        } else if (str.isNotEmpty) {
          result.add(str);
        }
      }
    }
    return result;
  }

  List<Map<String, String>> _getResolvedPrompts(List<dynamic> responses) {
    if (responses.isEmpty) return [];
    final editProfileCtrl = Get.isRegistered<EditProfileController>()
        ? Get.find<EditProfileController>()
        : Get.put(EditProfileController());
    final cachedQuestions = editProfileCtrl.editProfileQuestionsList;

    final result = <Map<String, String>>[];
    for (final resp in responses) {
      if (resp == null) continue;
      String? answer;
      String? questionText;

      if (resp is Map) {
        answer = resp['answer']?.toString();
        final qObj = resp['question'];
        if (qObj is Map) {
          questionText = qObj['question']?.toString() ?? qObj['text']?.toString();
        } else if (qObj is String && RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(qObj)) {
          final found = cachedQuestions.firstWhereOrNull((q) => q.id == qObj);
          if (found != null) questionText = found.question;
        } else if (resp['_id'] != null && RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(resp['_id'].toString())) {
          final found = cachedQuestions.firstWhereOrNull((q) => q.id == resp['_id'].toString());
          if (found != null) questionText = found.question;
        }

        if (questionText == null || questionText.isEmpty) {
          final cat = resp['category']?.toString();
          if (cat != null && cat.isNotEmpty) {
            questionText = cat.replaceAll('_', ' ').capitalizeFirst;
          }
        }
      }

      if (answer != null && answer.trim().isNotEmpty) {
        result.add({
          'question': questionText ?? 'About Me',
          'answer': answer.trim(),
        });
      }
    }
    return result;
  }

  Widget _buildSectionTitle(String title, PhosphorIconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: CraveColors.dark_red),
        SizedBox(width: 6.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade900,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Future<void> _navigateToChat() async {
    String targetAgoraUsername = _currentMatch.profile.agoraUsername;
    final targetUserId = _currentMatch.profile.id.isNotEmpty
        ? _currentMatch.profile.id
        : _currentMatch.matchUserId;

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

    final updatedMatch = _currentMatch.copyWith(
      matchUserId: targetUserId,
      profile: _currentMatch.profile.copyWith(
        id: targetUserId,
        agoraUsername: targetAgoraUsername,
      ),
    );

    NavigationService().push(
      page: ConversationScreen.path,
      arguments: {'userData': updatedMatch},
    );
  }

  void _showReportDialog(BuildContext context) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Report ${_currentMatch.profile.firstName}"),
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
              profileCtrl.reportUser(_currentMatch, reasonCtrl.text);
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
            profileCtrl.handleManualAction(_currentMatch, "dislike");
          },
          onClickIcon: Icon(
            PhosphorIcons.x(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(width: 9.w),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          opacity: 0.05,
          color: CraveColors.dark_red,
          onTap: () {
            profileCtrl.handleManualAction(_currentMatch, "superlike");
          },
          onClickIcon: Icon(
            PhosphorIcons.fire(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
        SizedBox(width: 9.w),
        HomeOptionsContainer(
          icon: Icon(
            PhosphorIcons.heart(PhosphorIconsStyle.light),
            color: CraveColors.dark_red,
          ),
          opacity: 0.05,
          color: CraveColors.dark_red,
          onTap: () {
            profileCtrl.handleManualAction(_currentMatch, "like");
          },
          onClickIcon: Icon(
            PhosphorIcons.heart(PhosphorIconsStyle.fill),
            color: CraveColors.dark_red,
          ),
        ),
      ],
    );
  }
}
