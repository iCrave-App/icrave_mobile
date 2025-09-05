import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../../utils/widgets/dialogs.dart';
import '../../../../utils/widgets/text_button.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../../../for_you/presentation/for_you_screen.dart';
import '../../data/date_details.dart';
import '../controllers/blind_date_controller.dart';

class MeetMatch extends StatefulWidget {
  static const String path = "/meetmatch";
  final Matche data;
  const MeetMatch({super.key, required this.data});

  @override
  State<MeetMatch> createState() => _MeetMatchState();
}

class _MeetMatchState extends State<MeetMatch> {
  PageController _imageController = PageController();
  int imageCurrentPage = 0;
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  DashboardController dashCtrl = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    final user = widget.data?.profile;
    if (user == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text("Invalid profile"),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                children: [
                  GestureDetector(
                      child: const Icon(Icons.arrow_back,
                          color: CraveColors.dark_red),
                      onTap: () {
                        // Navigator.pop(context);
                        NavigationService().pop();
                      }),
                  const SizedBox(width: 10),
                  Text(
                    "Meet ${user.firstName}",
                    style: CraveTextStyles.body1(context).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                  height: 400.h,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: PageView.builder(
                          controller: _imageController,
                          itemBuilder: (context, index) {
                            var image = user.pictures[index].url;
                            return CachedNetworkImage(
                              imageUrl: image,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) =>
                                  shimmerPlaceholder(),
                              placeholder: (context, url) =>
                                  shimmerPlaceholder(),
                            );
                          },
                          onPageChanged: (int val) {
                            setState(() {
                              imageCurrentPage = val;
                            });
                            // print("$imageCurrentPage");
                          },
                          itemCount: user.pictures.length,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        left: 10,
                        right: 10,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: buildIndicatorTiles(
                                user.pictures,
                                imageCurrentPage,
                                CraveColors.red,
                                const Color(0xFFDAD4CF)) as List<Widget>,
                          ),
                        ),
                      ),
                    ],
                  )),
              const SizedBox(
                height: 10,
              ),
              reactIcons(widget.data),
              const SizedBox(
                height: 20,
              ),
              RichText(
                  text: TextSpan(
                      style: CraveTextStyles.body1(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      children: [
                    TextSpan(text: "${user.firstName},"),
                    TextSpan(
                      text: " ${user.age}",
                      style: CraveTextStyles.body1(context).copyWith(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    )
                  ])),
              const SizedBox(height: 20),
              Text(
                "${user.bio ?? ""}",
                // "Sunshine seeker, coffer snob, and dog mom, when I'm not working, you can find me trying out new restaurants or planning my next adventure. Looking for someone to share laughs and make memories with",
                style: CraveTextStyles.body2(context).copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              locationIcons(user),
              const SizedBox(height: 40),
              CraveButton(
                  onPressed: () async {
                    //  final matchUserId = widget.data.id;
                    // await blindDateCtrl.acceptDateMatch(widget.data);
                    blindDateCtrl.goToSendMessageScreen(widget.data);
                    // NavigationService().push(page: BlindDateSent.path);
                    // blindDateCtrl.movetoMatches();
                  },
                  text: "Let's see where this could go"),
              CraveTextButton(
                onPressed: () async {
                  blindDateCtrl.goBackafterDecline();
                  // await blindDateCtrl.declineDateMatch(widget.data);
                  // NavigationService().pop();
                },
                text: "No, not interested",
              ),
              const SizedBox(height: 10),
            ]),
          ),
        ),
      ),
    );
  }

  locationIcons(MatchProfile user) {
    return Row(children: [
      Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            shape: BoxShape.rectangle,
            color: CraveColors.red.withOpacity(0.08),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                PhosphorIcon(
                  PhosphorIcons.mapPinArea(PhosphorIconsStyle.regular),
                  color: CraveColors.dark_red,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  "${user.distance}",
                  style: CraveTextStyles.body2(context).copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: CraveColors.dark_red,
                  ),
                )
              ],
            ),
          )),
      SizedBox(width: 20),
      Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            shape: BoxShape.rectangle,
            color: CraveColors.red.withOpacity(0.05),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                PhosphorIcon(
                  PhosphorIcons.house(PhosphorIconsStyle.regular),
                  color: CraveColors.dark_red,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  "Lives in Lagos",
                  style: CraveTextStyles.body2(context).copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: CraveColors.dark_red,
                  ),
                )
              ],
            ),
          )),
    ]);
  }

  reactIcons(Matche data) {
    return Row(
      children: [
        GestureDetector(
          // onTap: () {
          //   _handleManualAction(data, "share");
          // },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CraveColors.red.withOpacity(0.08),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: PhosphorIcon(
                PhosphorIcons.paperPlaneTilt(PhosphorIconsStyle.regular),
                color: CraveColors.dark_red,
                size: 18,
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        GestureDetector(
          onTap: () {
            _handleManualAction(data, "dislike");
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CraveColors.red.withOpacity(0.08),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: PhosphorIcon(
                PhosphorIcons.x(PhosphorIconsStyle.regular),
                color: CraveColors.dark_red,
                size: 18,
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        GestureDetector(
          onTap: () {
            _handleManualAction(data, "superlike");
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CraveColors.red.withOpacity(0.08),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: PhosphorIcon(
                PhosphorIcons.flame(PhosphorIconsStyle.regular),
                color: CraveColors.dark_red,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        GestureDetector(
          onTap: () {
            _handleManualAction(data, "like");
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CraveColors.red.withOpacity(0.08),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: PhosphorIcon(
                PhosphorIcons.heart(PhosphorIconsStyle.regular),
                color: CraveColors.dark_red,
              ),
            ),
          ),
        ),
      ],
    );
  }

  buildIndicatorTiles(list, currentPage, color, unColor) {
    List<Widget> indicators = [];
    // int length = list.length > 4 ? 4 : list.length;
    for (int i = 0; i < list.length; i++) {
      indicators.add(AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 5.0),
        height: 10.0,
        width: i == currentPage ? 20.0 : 8.0,
        decoration: BoxDecoration(
            // borderRadius: BorderRadius.circular(3),
            shape: BoxShape.circle,
            color: i == currentPage ? color : unColor),
      ));
    }
    return indicators;
  }

  Widget shimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Future<void> _handleManualAction(Matche data, String action) async {
    try {
      final matchResponse =
          await dashCtrl.interactMatch(data.profile.id, action);
      showLoading();
      if (matchResponse == null) {
        return;
      }
      ;
      NavigationService().pop();
      if (matchResponse.isMatch == true &&
          (action == 'like' || action == 'superlike')) {
        // blindDateCtrl.goToSendMessageScreen(data);
        // NavigationService().push(
        //   page: MatchedScreen.path,
        //   arguments: {"profile": profile},
        // );
      }
      HapticFeedback.selectionClick();
    } catch (e) {
      showError('Failed to process action: ${e.toString()}');
    }
  }
}
