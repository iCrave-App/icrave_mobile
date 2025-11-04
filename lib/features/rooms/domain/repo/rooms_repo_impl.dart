import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class RoomsRepoImpl extends RoomsRepo {
  final Api api;

  RoomsRepoImpl(this.api);

  @override
  getRooms(Map<String,dynamic> queryParams) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRooms,
        queryParameters: queryParams
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

    @override
  joinRoom(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.joinRoom(roomId),
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
  
  @override
  createRoom(FormData payload) {
    // TODO: implement createRoom
    throw UnimplementedError();
  }
  
  @override
  getChatInfo(String roomId) {
    // TODO: implement getChatInfo
    throw UnimplementedError();
  }
  
  @override
  getChatMemebers(String roomId, Map<String, dynamic> queryParams) {
    // TODO: implement getChatMemebers
    throw UnimplementedError();
  }
  
  @override
  getchatroomCategories() {
    // TODO: implement getchatroomCategories
    throw UnimplementedError();
  }
  
  @override
  leaveChatRoom(String roomId) {
    // TODO: implement leaveChatRoom
    throw UnimplementedError();
  }
}
