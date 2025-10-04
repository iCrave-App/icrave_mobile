import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/profile/domain/repository/profile_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class ProfileRepoImpl implements ProfileRepo {
  final Api api;

  ProfileRepoImpl({required this.api});

  @override
  updateUserProfile(formData) async {
    try {
      return await api.dio.patch(
        CraveEndpoints.updateUserProfile,
          data: formData, 
        //  options: Options(contentType: 'multipart/form-data')
          );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
  
  @override
  deleteUserAccount() async{
    try {
      return await api.dio.delete(
        CraveEndpoints.user,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }


}
