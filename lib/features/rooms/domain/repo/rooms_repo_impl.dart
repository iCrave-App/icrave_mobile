import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class RoomsRepoImpl extends RoomsRepo {
  final Api api;

  RoomsRepoImpl(this.api);

  @override
  getRooms() async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRooms,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  createRoom(String roomId ) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.createRoom,
        data: {'roomId': roomId},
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
  getRoomMembers(String roomId) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRoomMembers(roomId),
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}


