
import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/domain/model/join_community.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';


abstract class CommunityAllUseCase {
  Future<AppResult> execute(int page,{String search = "", String coordinates = ""});
}

class CommunityAllRequest implements CommunityAllUseCase {
  final Repository repository;

  CommunityAllRequest(this.repository);

  @override
  Future<AppResult> execute(int page,{String search = "", String coordinates = ""}) async {
    final response = await repository.communityAll(page,coordinates: coordinates,search: search);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class JoinCommunityUseCase {
  Future<AppResult> execute(JoinCommunity joinCommunity);
}

class JoinCommunityRequest implements JoinCommunityUseCase {
  final Repository repository;

  JoinCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(JoinCommunity joinCommunity) async {
    final response = await repository.joinCommunity(joinCommunity);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MyCommunityUseCase {
  Future<AppResult> execute(int page);
}

class MyCommunityRequest implements MyCommunityUseCase {
  final Repository repository;

  MyCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.communityMy(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class OwnRequestCommunityUseCase {
  Future<AppResult> execute(int page);
}

class OwnRequestCommunityRequest implements OwnRequestCommunityUseCase {
  final Repository repository;

  OwnRequestCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.qwnRequestCommunity(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class AddCommunityUseCase {
  Future<AppResult> execute(CreateCommunity createCommunity);
}

class AddCommunityRequest implements AddCommunityUseCase {
  final Repository repository;
  AddCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(CreateCommunity createCommunity) async {
    final response = await repository.createCommunity(createCommunity);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class DeleteCommunityUseCase {
  Future<AppResult> execute(String id);
}

class DeleteCommunityRequest implements DeleteCommunityUseCase {
  final Repository repository;
  DeleteCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(String id) async {
    final response = await repository.deleteCommunity(id);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class LeaveCommunityUseCase {
  Future<AppResult> execute(LeaveCommunity leaveCommunity);
}

class LeaveCommunityRequest implements LeaveCommunityUseCase {
  final Repository repository;
  LeaveCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(LeaveCommunity leaveCommunity) async {
    final response = await repository.leaveCommunity(leaveCommunity);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class UserRequestFromCommunityUseCase {
  Future<AppResult> execute(String communityId, int page);
}

class  UserRequestFromCommunityRequest implements UserRequestFromCommunityUseCase {
  final Repository repository;
  UserRequestFromCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(String communityId, int page) async {
    final response = await repository.userRequestFromCommunity(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class UserApplyCommunityUseCase {
  Future<AppResult> execute(ApplyDeclineUser applyDeclineUser);
}

class  UserApplyCommunityRequest implements UserApplyCommunityUseCase {
  final Repository repository;
  UserApplyCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(ApplyDeclineUser applyDeclineUser) async {
    final response = await repository.joinApplyCommunity(applyDeclineUser);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class UserDeclineCommunityUseCase {
  Future<AppResult> execute(ApplyDeclineUser applyDeclineUser);
}

class  UserDeclineCommunityRequest implements UserDeclineCommunityUseCase {
  final Repository repository;
  UserDeclineCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(ApplyDeclineUser applyDeclineUser) async {
    final response = await repository.joinDeclineCommunity(applyDeclineUser);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MyActiveCommunityUseCase {
  Future<AppResult> execute();
}

class  MyActiveCommunityRequest implements MyActiveCommunityUseCase {
  final Repository repository;
  MyActiveCommunityRequest(this.repository);

  @override
  Future<AppResult> execute() async {
    final response = await repository.myActiveCommunity();
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class UploadPhotoUseCase {
  Future<AppResult> execute(String filePath, String fileName,String id);
}
class UploadPhotoRequest implements UploadPhotoUseCase {
  final Repository repository;
  UploadPhotoRequest(this.repository,);

  @override
  Future<AppResult> execute(String filePath, String fileName,String id) async {
    FormData map = await formDataCommunityPhoto(filePath, fileName,id);
    final response = await repository.uploadPhotoCommunity(map);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class CommunitiesCountUseCase {
  Future<AppResult> execute();
}
class CommunitiesCountRequest implements CommunitiesCountUseCase {
  final Repository repository;
  CommunitiesCountRequest(this.repository,);

  @override
  Future<AppResult> execute() async {
    final response = await repository.communitiesCount();
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class CommunityMembersUseCase {
  Future<AppResult> execute(String communityId, int page);
}
class CommunityMembersRequest implements CommunityMembersUseCase {
  final Repository repository;
  CommunityMembersRequest(this.repository,);

  @override
  Future<AppResult> execute(String communityId, int page) async {
    final response = await repository.membersCommunity(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}