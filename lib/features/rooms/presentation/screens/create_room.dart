import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/rooms/data/room.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';
import 'package:icrave_mobile/utils/widgets/crave_drop_down.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CreateRoom extends StatefulWidget {
  static String path = "/createroom";

  const CreateRoom({super.key});

  @override
  State<CreateRoom> createState() => _CreateRoomState();
}

class _CreateRoomState extends State<CreateRoom> {
  RxString nameError = "".obs;

  clearNameError(_) => nameError.value = "";
  final nameController = TextEditingController();

  RxString categoryError = "".obs;

  clearCategoryError() => categoryError.value = "";
  final categoryController = TextEditingController();

  // late Rx<RoomCategory?> selectedRoom;

  List<String> rooms = [
    "Select Category",
    "For you",
    "Trending",
    "Hot Topics",
    "Football",
    "Comedy"
  ];

  @override
  Widget build(BuildContext context) {
    // Convert to RoomCategory list
    List<RoomCategory> roomCategories = rooms
        .asMap()
        .entries
        .map((entry) {
      final index = entry.key + 1; // Generate ID starting from 1
      return RoomCategory(
        entry.value, // Name from original list
        index.toString(), // Convert index to String ID
      );
    }).toList();

    return Scaffold(
      appBar:  const OnboardingAppBar(
          height: 150,
          hasBackButton: true,
          headerText: "Create your own room                          ",
          subText: "Lorem Ipsum Lorem Ipsum                          ",
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 15.h,
                  ),
                  CraveTextField(
                    controller: nameController,
                    errorMessage: nameError.value,
                    onChanged: clearNameError,
                    keyboardType: TextInputType.text,
                    labelText: "Enter your name Address",
                    autoValidateMode: AutovalidateMode.onUserInteraction,
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  CraveDropdown<RoomCategory>(
                    value: roomCategories.first,
                    items: roomCategories.map((category) =>
                        DropdownMenuItem(
                          value: category,
                          child: _buildDropdownItem(category),
                        )).toList(),
                    onChanged: (newValue) => handleCategoryChange(newValue),
                    labelText: "Room Category",
                    errorText: categoryError.value.isEmpty ? null: categoryError.value ,
                    dropdownColor: Colors.white,
                    menuHeight: 400,
                    itemHeight: 64,
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  InkWell(
                    onTap: (){
                      print("Getting permissions");
                    },
                    child: Text("Room Permissions", style: CraveTextStyles.body2(context).copyWith(
                      color: CraveColors.dark_red,
                      fontSize: 14.sp
                    ),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  CraveButton(
                      onPressed: () {
                        NavigationService().push(page: RoomScreen.path);
                      },
                      text: "Next"),
                  SizedBox(
                    height: 13.h,
                  ),
                ],
              )


            ],
          ),
        ),
      ),
    );
  }


  RoomCategory?  handleCategoryChange(newValue) {

//  selectedRoom.value = newValue;
  categoryController.text = newValue?.name ?? '';
  clearCategoryError();

  }


  // Item builder method
  Widget _buildDropdownItem(RoomCategory category) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            category.name,
            style: CraveTextStyles.body2(context).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w400
            ),
          ),
          SizedBox(height: 120.h,)
        ],
      ),
    );
  }
}

