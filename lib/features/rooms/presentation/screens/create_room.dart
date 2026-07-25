import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';
import 'package:icrave_mobile/utils/widgets/crave_drop_down.dart';

class CreateRoom extends StatefulWidget {
  static String path = "/createroom";

  const CreateRoom({super.key});

  @override
  State<CreateRoom> createState() => _CreateRoomState();
}

class _CreateRoomState extends State<CreateRoom> {
  final RoomsController roomCtrl = Get.find<RoomsController>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  RxString nameError = "".obs;
  RxString categoryError = "".obs;

  Category? selectedCategory;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    if (roomCtrl.categories.isEmpty) {
      roomCtrl.fetchCategories();
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  void _submitCreateRoom() async {
    nameError.value = "";
    categoryError.value = "";

    final name = nameController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty) {
      nameError.value = "Room name is required";
      return;
    }

    if (selectedCategory == null) {
      categoryError.value = "Please select a room category";
      return;
    }

    Map<String, dynamic> map = {
      'groupName': name,
      'description': description.isNotEmpty ? description : "A room for $name",
      'categoryId': selectedCategory!.id,
      'roomType': 'FREE',
    };

    if (_imageFile != null) {
      map['avatar'] = await dio.MultipartFile.fromFile(
        _imageFile!.path,
        filename: 'avatar.jpg',
      );
    }

    final formData = dio.FormData.fromMap(map);

    final success = await roomCtrl.createRoom(formData);
    if (success) {
      NavigationService().pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        height: 140,
        hasBackButton: true,
        headerText: "Create your room",
        subText: "Set the mood for meaningful conversations with your cravers",
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Image Picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 45.r,
                        backgroundColor: CraveColors.reddish_orange.withOpacity(0.15),
                        backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                        child: _imageFile == null
                            ? Icon(
                                Icons.camera_alt,
                                color: CraveColors.dark_red,
                                size: 32.sp,
                              )
                            : null,
                      ),
                      Container(
                        padding: EdgeInsets.all(4.r),
                        decoration: const BoxDecoration(
                          color: CraveColors.dark_red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Center(
                child: Text(
                  "Tap to select room avatar",
                  style: CraveTextStyles.caption1(context).copyWith(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              // Room Name
              Obx(() => CraveTextField(
                    controller: nameController,
                    errorMessage: nameError.value,
                    onChanged: (_) => nameError.value = "",
                    keyboardType: TextInputType.text,
                    labelText: "Room Name",
                    hintText: "e.g. Sunset Vibes Lounge",
                    autoValidateMode: AutovalidateMode.onUserInteraction,
                  )),
              SizedBox(height: 16.h),

              // Room Description
              CraveTextField(
                controller: descriptionController,
                keyboardType: TextInputType.text,
                labelText: "Description",
                hintText: "What is this room about?",
                autoValidateMode: AutovalidateMode.onUserInteraction,
              ),
              SizedBox(height: 16.h),

              // Category Selector
              Obx(() {
                final categories = roomCtrl.categories;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CraveDropdown<Category>(
                      value: selectedCategory,
                      hintText: "Select Category",
                      items: categories.map((cat) {
                        return DropdownMenuItem<Category>(
                          value: cat,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Text(
                              cat.name,
                              style: CraveTextStyles.body2(context).copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          selectedCategory = newValue;
                          categoryError.value = "";
                        });
                      },
                      labelText: "Room Category",
                      errorText: categoryError.value.isEmpty ? null : categoryError.value,
                      dropdownColor: Colors.white,
                      menuHeight: 300,
                    ),
                  ],
                );
              }),
              SizedBox(height: 36.h),

              // Create Room Submit Button
              CraveButton(
                onPressed: _submitCreateRoom,
                text: "Create Room",
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
