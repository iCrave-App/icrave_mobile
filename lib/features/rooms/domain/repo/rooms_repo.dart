import 'package:dio/dio.dart';

abstract class RoomsRepo {
   getchatroomCategories();
  getRooms(Map<String, dynamic> queryParams);
  joinRoom(String roomId);
   createRoom(FormData payload);
    getChatInfo(String roomId);
  getChatMemebers(String roomId, Map<String, dynamic> queryParams);
  leaveChatRoom(String roomId);

}