import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class PhoneField extends StatelessWidget {
  TextEditingController controller;
  String errorMessage;
  Function(String) onChanged;


  PhoneField({super.key, required this.controller, required  this.errorMessage, required this.onChanged});

  @override
  Widget build(BuildContext context) {

   AuthController authCtrl= Get.find<AuthController>();

    return Row(
      children: [
        _countryCode(authCtrl),
        SizedBox(width: 10.w,),
        Expanded(
          child: CraveTextField(
            maxLength: 11,
            controller: controller,
            onChanged: onChanged,
            errorMessage: errorMessage,
            keyboardType: TextInputType.phone,
            labelText: "Enter Mobile Number",
            autoValidateMode: AutovalidateMode.onUserInteraction,
          ),
        ),
      ],
    );
  }

  _countryCode(AuthController authCtrl){
    return Container(
      width: 115.w, // Width of the container
      height: 45.h, // Height of the container
      decoration: BoxDecoration(
        color: CraveColors.cont_bg_grey,
        borderRadius:BorderRadius.circular(5),// Background color for the container
      ),
      child: CountryCodePicker(
        showDropDownButton: true,
        onChanged: (code){
          print("Dial Code ${code.dialCode!.substring(1)}");
         authCtrl.countryCode.value= code.dialCode!.substring(1);
        },
        onInit: (code){
          authCtrl.countryCode.value= code!.dialCode!.substring(1);
        },
        initialSelection: 'NG',
        favorite: ['+234','NG'],
        showCountryOnly: false,
        showOnlyCountryWhenClosed: false,
        padding: EdgeInsets.only(left: 0, right: 0),
        alignLeft: false,
      ),
    );
  }
/*
  phoneIcon(BuildContext context){
    return Container(
      width: 88.w, // Width of the container
      height: 45.h, // Height of the container
      decoration: BoxDecoration(
        color: CraveColors.cont_bg_grey,
        borderRadius:BorderRadius.circular(5),// Background color for the container
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SvgPicture.asset(
              "${CraveConstants.baseSvg}/flag.svg", // Path to your SVG icon
              width: 20.w, // Size of the phone icon
              height: 20.h, // Size of the phone icon
            ),
            Text("+234", style: CraveTextStyles.body2(context).copyWith(
              fontSize: 14, fontWeight: FontWeight.w400,
              color: Colors.grey.withOpacity(0.75)
            ),)
          ],
        ),
      ),
    );

  }

 */
}
