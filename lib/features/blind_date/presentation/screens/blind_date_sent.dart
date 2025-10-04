import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_waiting.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';

class BlindDateSent extends StatefulWidget {
  static const String path = "/blindDateSent";
  const BlindDateSent({super.key});

  @override
  State<BlindDateSent> createState() => _BlindDateSentState();
}

class _BlindDateSentState extends State<BlindDateSent> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
      ),
      body: Container(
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
                    image: AssetImage("${CraveConstants.baseImg}/confetti.png"),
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
                  "Your blind date request has been sent, Get ready--or someone exciting might be just around the corner!",
                  style: TextStyle(
                      fontFamily: "Barlow",
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF161616))),
              const SizedBox(height: 110),
              CraveButton(
                  onPressed: () {
                    NavigationService().push(page: BlindDateWaiting.path);
                  },
                  text: "Okay"),
                        ],
                      ),
            )),
      ),
    );
  }
}
