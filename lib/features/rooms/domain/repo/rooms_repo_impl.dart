import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class RoomsRepoImpl extends RoomsRepo {
  final Api api;

  RoomsRepoImpl(this.api);

  @override
  getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm}) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRooms(page: page, limit: limit, categoryId: categoryId, searchTerm: searchTerm),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  getRoomCategories() async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRoomCategories,
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  createRoom(dynamic data) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.createRoom,
        data: data,
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  joinRoom(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.joinRoom(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  getRoomMembers(String roomId) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getRoomMembers(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }
}


