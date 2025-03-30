import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/explore_card.dart';
import 'package:icrave_mobile/features/explore/data/explore.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/explore_matches_screen.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';

class ForYouScreen extends StatefulWidget {
  ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CraveRoundedAppBar(
          "For You",
          subText: "Immerse yourself in new experiences and discoveries.",
        ),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [


            ],
          ),
        ));


  }



}
