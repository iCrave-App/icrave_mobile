import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/chat/data/new_message.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/profile_item.dart';
import 'package:icrave_mobile/features/rooms/data/room.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/create_room.dart';
import 'package:icrave_mobile/features/rooms/presentation/widgets/room_card.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class RoomScreen extends StatefulWidget {
  static String path = "/roomscreen";

  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {

  List<Room> myRooms = [
    Room("My Foodies", "", PhosphorIcon(PhosphorIcons.hamburger(PhosphorIconsStyle.fill), color: CraveColors.dark_red,),),
    Room("Ajala Travels", "", PhosphorIcon(PhosphorIcons.suitcaseRolling(PhosphorIconsStyle.fill),color: CraveColors.dark_red,)),
    Room("Wizkid FC", "", PhosphorIcon(PhosphorIcons.musicNotes(PhosphorIconsStyle.fill), color: CraveColors.dark_red,),),
    Room("30BG FC", "", PhosphorIcon(PhosphorIcons.musicNotes(PhosphorIconsStyle.fill), color: CraveColors.dark_red,),),
  ];

  List<String> rooms = [
    "For you",
    "Trending",
    "Hot Topics",
    "Football",
    "Comedy"
  ];

  @override
  Widget build(BuildContext context) {

    RxString selectedItem="For you".obs;

    return Scaffold(
      appBar: CraveRoundedAppBar(
        "The Room",
        subText:
            "Connect with like-minded individuals, and spark meaningful connections",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              SizedBox(height: 10.h,),
              Container(
                height: 40.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      String item = rooms[index];
                      return Container(
                        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                        child:
                        Obx((){
                          bool isSelected= selectedItem.value == item;
                          return  GestureDetector(
                            onTap: (){
                              selectedItem.value=item;
                            },
                            child:
        
                                Container(
                             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
        
                                    shape: BoxShape.rectangle,
                                   borderRadius:  BorderRadius.circular(4.r),
                            color: isSelected ? CraveColors.dark_red : CraveColors.cont_bg_grey
                                  ),
                                  child: Center(child: Text(
                                    item,
                                    textAlign: TextAlign.center,
                                    style: CraveTextStyles.caption1(context)
                                        .copyWith(color: isSelected ? Colors.white :  CraveColors.dark_red),
                                  ),),
                                )
                          );
                        })
        
                      );
                    }),
              ),
              SizedBox(height: 30.h,),
              displayRooms(),
              SizedBox(height: 90.h,),
              CraveButton(onPressed: (){
               NavigationService().push(page: CreateRoom.path);
              }, text: "Create your own Room")
            ],
          ),
        ),
      ),
    );
  }

  displayRooms(){

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns
        mainAxisSpacing: 10, // Vertical spacing between items
        crossAxisSpacing: 10, // Horizontal spacing between items
        childAspectRatio: 1, // Square items (adjust based on your design needs)
      ),
      itemCount: myRooms.length, // Essential for finite item count
      itemBuilder: (context, index) {
        final room = myRooms[index];
        return RoomCard(
          title: room.name,
          cravers: 10, // Consider making this dynamic if possible
          asset: room.icon,
          onTap: () => _handleRoomTap(room), // Add actual tap handler
          width: 150.w,
          height: 150.h,
        );
      },
    );


  }

  void _handleRoomTap(Room room) {
    // Add navigation or state management logic
    print('Selected room: ${room.name}');
  }


}
