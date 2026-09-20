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

  @override
  startLiveStage(String roomId, String title) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.startLiveStage(roomId),
        data: {'title': title},
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  endLiveStage(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.endLiveStage(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  joinLiveStage(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.joinLiveStage(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  leaveLiveStage(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.leaveLiveStage(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  raiseHandLiveStage(String roomId) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.raiseHandLiveStage(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  handleHandActionLiveStage(String roomId, String targetUserId, String action) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.handleHandActionLiveStage(roomId),
        data: {'targetUserId': targetUserId, 'action': action},
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  toggleStageMute(String roomId, bool isMuted) async {
    try {
      return await api.dio!.patch(
        CraveEndpoints.toggleStageMute(roomId),
        data: {'isMuted': isMuted},
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  getActiveLiveStages() async {
    try {
      return await api.dio!.get(
        CraveEndpoints.activeLiveStages,
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }

  @override
  getLiveStageInfo(String roomId) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getLiveStageInfo(roomId),
      );
    } catch (e) {
      if (e is DioException) {
        return api.handleError(e);
      }
      rethrow;
    }
  }
}
