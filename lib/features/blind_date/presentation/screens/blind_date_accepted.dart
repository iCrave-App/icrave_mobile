import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import 'matches_screen.dart';

class BlindDateAccepted extends StatefulWidget {
  static const String path = "/blinddateaccepted";
  const BlindDateAccepted({super.key});

  @override
  State<BlindDateAccepted> createState() => _BlindDateAcceptedState();
}

class _BlindDateAcceptedState extends State<BlindDateAccepted> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 50.h,
              ),
              Container(
                height: size.height,
                width: size.width,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(
                        "${CraveConstants.baseImg}/floating_blue_hearts.png"),
                  ),
                ),
                child: SingleChildScrollView(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 150,
                      ),
                      Container(
                        height: 198,
                        width: 259,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: AssetImage(
                                "${CraveConstants.baseImg}/confetti.png"),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 28.0),
                              child: Image.asset(
                                height: 128,
                                width: 128,
                                "${CraveConstants.baseImg}/green_check_mark.png",
                              ),
                            ),
                            const Text("You're all set! ",
                                style: TextStyle(
                                    fontFamily: "Barlow",
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF161616)))
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                          textAlign: TextAlign.center,
                          "PS: Awaiting a green light from the one who started this blind date",
                          style: TextStyle(
                              fontFamily: "Barlow",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF161616))),
                      const SizedBox(height: 110),
                      CraveButton(
                          onPressed: () {
                            NavigationService().pop();
                          },
                          text: "Okay"),
                    ],
                  ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
